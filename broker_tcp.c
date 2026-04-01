#define _POSIX_C_SOURCE 200809L

/*
 * broker_tcp.c
 *
 * Rol:
 *   Este programa es el broker de la variante TCP. Acepta conexiones
 *   de publishers y subscribers, interpreta comandos de texto y
 *   redistribuye mensajes a los clientes suscritos a cada tema.
 *
 * Particularidades de esta implementacion:
 *   - Usa select para atender varios sockets sin hilos.
 *   - Mantiene un buffer por cliente para reconstruir lineas TCP.
 *   - Conserva mensajes retenidos por tema para subscribers tardios.
 */

#include <arpa/inet.h>
#include <errno.h>
#include <netinet/in.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <unistd.h>

#define MAX_CLIENTS 32
#define MAX_TOPICS_PER_CLIENT 16
#define MAX_TOPIC_LEN 64
#define MAX_RETAINED_MESSAGES 128
#define BUFFER_SIZE 1024

/*
 * Client
 * ------
 * Representa un cliente TCP conectado al broker.
 *
 * Campos:
 *   - active:
 *       indica si la posicion del arreglo esta ocupada.
 *   - fd:
 *       descriptor del socket conectado a ese cliente.
 *   - topic_count:
 *       numero de temas registrados para este cliente.
 *   - topics:
 *       arreglo fijo con los nombres de los temas.
 *   - buffer:
 *       acumulador para bytes recibidos desde TCP.
 *   - buffer_len:
 *       cantidad de bytes validos almacenados actualmente.
 *   - addr:
 *       direccion remota del cliente, util para logging.
 */
typedef struct {
    int active;
    int fd;
    int topic_count;
    char topics[MAX_TOPICS_PER_CLIENT][MAX_TOPIC_LEN];
    char buffer[BUFFER_SIZE];
    int buffer_len;
    struct sockaddr_in addr;
} Client;

/*
 * RetainedMessage
 * ---------------
 * Estructura que guarda un mensaje retenido por el broker.
 *
 * Campos:
 *   - active:
 *       indica si la entrada contiene un mensaje valido.
 *   - topic:
 *       tema al que pertenece el mensaje.
 *   - message:
 *       texto original publicado.
 *
 * Uso:
 *   Cuando un subscriber se registra despues de que ya hubo
 *   publicaciones, el broker puede reenviar estos mensajes retenidos.
 */
typedef struct {
    int active;
    char topic[MAX_TOPIC_LEN];
    char message[BUFFER_SIZE];
} RetainedMessage;

/*
 * print_usage
 * -----------
 * Entrada:
 *   - program_name: nombre del ejecutable.
 *
 * Salida:
 *   - Imprime en stderr el formato correcto de uso.
 */
static void print_usage(const char *program_name) {
    fprintf(stderr, "Uso: %s <puerto>\n", program_name);
}

/*
 * trim_line
 * ---------
 * Entrada:
 *   - line: cadena modificable terminada en '\0'.
 *
 * Salida:
 *   - No retorna valor; elimina saltos de linea finales.
 *
 * Uso:
 *   El protocolo de aplicacion en TCP usa lineas terminadas en '\n'.
 *   Antes de parsearlas se limpian posibles '\n' y '\r'.
 */
static void trim_line(char *line) {
    size_t len = strlen(line);
    while (len > 0 && (line[len - 1] == '\n' || line[len - 1] == '\r')) {
        line[len - 1] = '\0';
        len--;
    }
}

/*
 * send_all
 * --------
 * Entrada:
 *   - fd: socket TCP de destino.
 *   - data: cadena terminada en '\0' que debe enviarse completa.
 *
 * Salida:
 *   - 0 si todos los bytes se enviaron.
 *   - -1 si send falla o si la conexion se cierra.
 *
 * Motivacion:
 *   TCP permite envios parciales; por eso esta rutina insiste hasta
 *   que el total de bytes enviados coincide con strlen(data).
 */
static int send_all(int fd, const char *data) {
    size_t total = 0;
    size_t length = strlen(data);

    while (total < length) {
        ssize_t sent = send(fd, data + total, length - total, 0);
        if (sent <= 0) {
            return -1;
        }
        total += (size_t)sent;
    }

    return 0;
}

/*
 * same_topic
 * ----------
 * Entrada:
 *   - a, b: nombres de temas.
 *
 * Salida:
 *   - 1 si ambos temas son iguales.
 *   - 0 si son distintos.
 */
static int same_topic(const char *a, const char *b) {
    return strcmp(a, b) == 0;
}

/*
 * has_topic
 * ---------
 * Entrada:
 *   - client: cliente TCP ya registrado.
 *   - topic: tema a consultar.
 *
 * Salida:
 *   - 1 si el cliente ya esta suscrito a ese tema.
 *   - 0 si no lo esta.
 */
static int has_topic(const Client *client, const char *topic) {
    int i;
    for (i = 0; i < client->topic_count; i++) {
        if (same_topic(client->topics[i], topic)) {
            return 1;
        }
    }
    return 0;
}

/*
 * add_topic
 * ---------
 * Entrada:
 *   - client: cliente cuyo listado de temas se actualizara.
 *   - topic: nuevo tema a registrar.
 *
 * Salida:
 *   - No retorna valor.
 *
 * Reglas:
 *   - Si el cliente ya esta suscrito, no duplica la entrada.
 *   - Si se alcanzo la capacidad maxima, ignora la peticion.
 */
static void add_topic(Client *client, const char *topic) {
    if (client->topic_count >= MAX_TOPICS_PER_CLIENT) {
        return;
    }

    if (has_topic(client, topic)) {
        return;
    }

    strncpy(client->topics[client->topic_count], topic, MAX_TOPIC_LEN - 1);
    client->topics[client->topic_count][MAX_TOPIC_LEN - 1] = '\0';
    client->topic_count++;
}

/*
 * remove_client
 * -------------
 * Entrada:
 *   - clients: tabla global de clientes TCP.
 *   - index: posicion del cliente a retirar.
 *
 * Salida:
 *   - No retorna valor.
 *
 * Efecto lateral:
 *   Cierra el socket del cliente, limpia su estado y deja la posicion
 *   disponible para una conexion futura.
 */
static void remove_client(Client clients[], int index) {
    if (!clients[index].active) {
        return;
    }

    printf("TCP broker: cliente desconectado fd=%d\n", clients[index].fd);
    close(clients[index].fd);
    clients[index].active = 0;
    clients[index].fd = -1;
    clients[index].topic_count = 0;
    clients[index].buffer_len = 0;
}

/*
 * forward_message
 * ---------------
 * Entrada:
 *   - clients: tabla de clientes TCP.
 *   - topic: tema del mensaje.
 *   - message: contenido textual del evento.
 *
 * Salida:
 *   - No retorna valor.
 *
 * Funcion:
 *   Construye una linea "MSG <tema> <mensaje>\n" y la envia a todos
 *   los clientes activos que esten suscritos a ese tema.
 */
static void forward_message(Client clients[], const char *topic, const char *message) {
    char out[BUFFER_SIZE];
    int i;

    snprintf(out, sizeof(out), "MSG %s %s\n", topic, message);

    for (i = 0; i < MAX_CLIENTS; i++) {
        if (!clients[i].active) {
            continue;
        }
        if (!has_topic(&clients[i], topic)) {
            continue;
        }
        if (send_all(clients[i].fd, out) < 0) {
            remove_client(clients, i);
        }
    }
}

/*
 * send_retained_messages
 * ----------------------
 * Entrada:
 *   - retained_messages: historial retenido del broker.
 *   - clients: tabla de clientes conectados.
 *   - index: cliente destino.
 *   - topic: tema que acaba de suscribirse.
 *
 * Salida:
 *   - No retorna valor.
 *
 * Uso:
 *   Se llama inmediatamente despues de una suscripcion exitosa para
 *   entregar al cliente cualquier mensaje retenido de ese tema.
 *
 * Detalle:
 *   El recorrido se hace desde el final hacia el inicio para priorizar
 *   las entradas mas recientes cuando existen varias coincidencias.
 */
static void send_retained_messages(const RetainedMessage retained_messages[],
                                   Client clients[],
                                   int index,
                                   const char *topic) {
    int i;

    for (i = MAX_RETAINED_MESSAGES - 1; i >= 0; i--) {
        char out[BUFFER_SIZE];

        if (!retained_messages[i].active) {
            continue;
        }
        if (!same_topic(retained_messages[i].topic, topic)) {
            continue;
        }

        snprintf(out,
                 sizeof(out),
                 "MSG %s %s\n",
                 retained_messages[i].topic,
                 retained_messages[i].message);

        if (send_all(clients[index].fd, out) < 0) {
            remove_client(clients, index);
            return;
        }
    }
}

/*
 * store_retained_message
 * ----------------------
 * Entrada:
 *   - retained_messages: arreglo fijo de mensajes retenidos.
 *   - topic: tema asociado al mensaje.
 *   - message: contenido publicado.
 *
 * Salida:
 *   - No retorna valor.
 *
 * Politica de almacenamiento:
 *   - Si ya existe un mensaje retenido para el tema, actualiza su
 *     contenido con la publicacion mas reciente.
 *   - Si no existe, utiliza la primera posicion libre disponible.
 *   - Si no hay espacio libre, la publicacion no se agrega al historial.
 */
static void store_retained_message(RetainedMessage retained_messages[],
                                   const char *topic,
                                   const char *message) {
    int i;

    for (i = 0; i < MAX_RETAINED_MESSAGES; i++) {
        if (retained_messages[i].active &&
            strcmp(retained_messages[i].topic, topic) == 0) {
            strncpy(retained_messages[i].message, message, BUFFER_SIZE - 1);
            retained_messages[i].message[BUFFER_SIZE - 1] = '\0';
            return;
        }
    }

    for (i = 0; i < MAX_RETAINED_MESSAGES; i++) {
        if (!retained_messages[i].active) {
            retained_messages[i].active = 1;
            strncpy(retained_messages[i].topic, topic, MAX_TOPIC_LEN - 1);
            retained_messages[i].topic[MAX_TOPIC_LEN - 1] = '\0';
            strncpy(retained_messages[i].message, message, BUFFER_SIZE - 1);
            retained_messages[i].message[BUFFER_SIZE - 1] = '\0';
            return;
        }
    }
}

/*
 * handle_command
 * --------------
 * Entrada:
 *   - clients: tabla de clientes conectados.
 *   - retained_messages: arreglo de mensajes retenidos.
 *   - index: cliente que envio la linea.
 *   - line: linea completa recibida desde TCP.
 *
 * Salida:
 *   - No retorna valor.
 *
 * Comandos soportados:
 *   - SUB <tema>
 *   - PUB <tema> <mensaje>
 *
 * Efectos:
 *   - Registra suscripciones.
 *   - Almacena mensajes retenidos.
 *   - Reenvia publicaciones a los subscribers correspondientes.
 */
static void handle_command(Client clients[],
                           RetainedMessage retained_messages[],
                           int index,
                           char *line) {
    char *topic;
    char *message;
    char *separator;

    trim_line(line);
    if (line[0] == '\0') {
        return;
    }

    if (strncmp(line, "SUB ", 4) == 0) {
        topic = line + 4;
        if (topic[0] == '\0') {
            send_all(clients[index].fd, "ERR tema invalido\n");
            return;
        }

        add_topic(&clients[index], topic);
        printf("TCP broker: fd=%d suscrito a %s\n", clients[index].fd, topic);
        if (send_all(clients[index].fd, "OK SUB\n") < 0) {
            remove_client(clients, index);
            return;
        }
        send_retained_messages(retained_messages, clients, index, topic);
        return;
    }

    if (strncmp(line, "PUB ", 4) == 0) {
        topic = line + 4;
        separator = strchr(topic, ' ');
        if (separator == NULL) {
            send_all(clients[index].fd, "ERR formato PUB\n");
            return;
        }

        *separator = '\0';
        message = separator + 1;

        if (topic[0] == '\0' || message[0] == '\0') {
            send_all(clients[index].fd, "ERR formato PUB\n");
            return;
        }

        printf("TCP broker: tema=%s mensaje=%s\n", topic, message);
        store_retained_message(retained_messages, topic, message);
        forward_message(clients, topic, message);
        return;
    }

    send_all(clients[index].fd, "ERR comando desconocido\n");
}

/*
 * handle_client_data
 * ------------------
 * Entrada:
 *   - clients: tabla de clientes TCP.
 *   - retained_messages: historial retenido del broker.
 *   - index: posicion del cliente origen.
 *
 * Salida:
 *   - No retorna valor.
 *
 * Funcion:
 *   Lee bytes desde el socket, los acumula en el buffer del cliente
 *   y extrae lineas completas separadas por '\n'. Cada linea completa
 *   se entrega a handle_command para su parseo.
 *
 * Motivacion:
 *   TCP entrega un flujo de bytes, no mensajes delimitados. Por eso
 *   el broker necesita reconstruir lineas de aplicacion manualmente.
 */
static void handle_client_data(Client clients[], RetainedMessage retained_messages[], int index) {
    char recv_buffer[BUFFER_SIZE];
    ssize_t received;

    received = recv(clients[index].fd, recv_buffer, sizeof(recv_buffer) - 1, 0);
    if (received <= 0) {
        remove_client(clients, index);
        return;
    }

    if (clients[index].buffer_len + received >= BUFFER_SIZE) {
        clients[index].buffer_len = 0;
        send_all(clients[index].fd, "ERR mensaje demasiado largo\n");
        return;
    }

    memcpy(clients[index].buffer + clients[index].buffer_len, recv_buffer, (size_t)received);
    clients[index].buffer_len += (int)received;
    clients[index].buffer[clients[index].buffer_len] = '\0';

    while (1) {
        char *newline = strchr(clients[index].buffer, '\n');
        char line[BUFFER_SIZE];
        int line_length;

        if (newline == NULL) {
            break;
        }

        line_length = (int)(newline - clients[index].buffer) + 1;
        memcpy(line, clients[index].buffer, (size_t)line_length);
        line[line_length] = '\0';

        memmove(clients[index].buffer,
                clients[index].buffer + line_length,
                (size_t)(clients[index].buffer_len - line_length));
        clients[index].buffer_len -= line_length;
        clients[index].buffer[clients[index].buffer_len] = '\0';

        handle_command(clients, retained_messages, index, line);
        if (!clients[index].active) {
            return;
        }
    }
}

/*
 * create_server_socket
 * --------------------
 * Entrada:
 *   - port: puerto donde el broker debe quedar escuchando.
 *
 * Salida:
 *   - Descriptor del socket servidor listo para accept.
 *   - -1 si falla alguna etapa de creacion o configuracion.
 *
 * Pasos:
 *   1. socket(AF_INET, SOCK_STREAM)
 *   2. setsockopt(SO_REUSEADDR)
 *   3. bind al puerto solicitado
 *   4. listen con capacidad MAX_CLIENTS
 */
static int create_server_socket(int port) {
    int server_fd;
    int yes = 1;
    struct sockaddr_in server_addr;

    server_fd = socket(AF_INET, SOCK_STREAM, 0);
    if (server_fd < 0) {
        perror("socket");
        return -1;
    }

    if (setsockopt(server_fd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof(yes)) < 0) {
        perror("setsockopt");
        close(server_fd);
        return -1;
    }

    memset(&server_addr, 0, sizeof(server_addr));
    server_addr.sin_family = AF_INET;
    server_addr.sin_addr.s_addr = htonl(INADDR_ANY);
    server_addr.sin_port = htons((unsigned short)port);

    if (bind(server_fd, (struct sockaddr *)&server_addr, sizeof(server_addr)) < 0) {
        perror("bind");
        close(server_fd);
        return -1;
    }

    if (listen(server_fd, MAX_CLIENTS) < 0) {
        perror("listen");
        close(server_fd);
        return -1;
    }

    return server_fd;
}

/*
 * accept_client
 * -------------
 * Entrada:
 *   - server_fd: socket de escucha del broker.
 *   - clients: tabla de clientes donde se insertara la nueva conexion.
 *
 * Salida:
 *   - No retorna valor.
 *
 * Funcion:
 *   Acepta una conexion entrante y la guarda en la primera posicion
 *   libre del arreglo. Si la tabla esta llena, responde con error
 *   y cierra el socket recien aceptado.
 */
static void accept_client(int server_fd, Client clients[]) {
    int i;
    int client_fd;
    socklen_t client_len;
    struct sockaddr_in client_addr;

    client_len = sizeof(client_addr);
    client_fd = accept(server_fd, (struct sockaddr *)&client_addr, &client_len);
    if (client_fd < 0) {
        perror("accept");
        return;
    }

    for (i = 0; i < MAX_CLIENTS; i++) {
        if (!clients[i].active) {
            clients[i].active = 1;
            clients[i].fd = client_fd;
            clients[i].topic_count = 0;
            clients[i].buffer_len = 0;
            clients[i].addr = client_addr;
            clients[i].buffer[0] = '\0';

            printf("TCP broker: nuevo cliente fd=%d ip=%s puerto=%d\n",
                   client_fd,
                   inet_ntoa(client_addr.sin_addr),
                   ntohs(client_addr.sin_port));
            return;
        }
    }

    send_all(client_fd, "ERR broker lleno\n");
    close(client_fd);
}

/*
 * main
 * ----
 * Argumentos esperados:
 *   argv[1] = puerto TCP del broker
 *
 * Flujo:
 *   1. Valida argumentos y puerto.
 *   2. Inicializa las tablas de clientes y mensajes retenidos.
 *   3. Crea el socket servidor.
 *   4. Ignora SIGPIPE para evitar terminar si un cliente se desconecta
 *      mientras el broker intenta escribirle.
 *   5. Entra en un ciclo principal basado en select.
 *   6. Acepta nuevas conexiones y procesa datos de clientes activos.
 *
 * Salida:
 *   - Retorna 0 si finaliza de forma normal.
 *   - Retorna 1 si falla la configuracion inicial.
 */
int main(int argc, char *argv[]) {
    int port;
    int server_fd;
    Client clients[MAX_CLIENTS];
    RetainedMessage retained_messages[MAX_RETAINED_MESSAGES];
    int i;

    if (argc != 2) {
        print_usage(argv[0]);
        return 1;
    }

    port = atoi(argv[1]);
    if (port <= 0) {
        print_usage(argv[0]);
        return 1;
    }

    for (i = 0; i < MAX_CLIENTS; i++) {
        clients[i].active = 0;
        clients[i].fd = -1;
        clients[i].topic_count = 0;
        clients[i].buffer_len = 0;
    }

    for (i = 0; i < MAX_RETAINED_MESSAGES; i++) {
        retained_messages[i].active = 0;
    }

    server_fd = create_server_socket(port);
    if (server_fd < 0) {
        return 1;
    }

    signal(SIGPIPE, SIG_IGN);

    printf("TCP broker escuchando en el puerto %d\n", port);

    while (1) {
        fd_set read_fds;
        int max_fd = server_fd;

        FD_ZERO(&read_fds);
        FD_SET(server_fd, &read_fds);

        for (i = 0; i < MAX_CLIENTS; i++) {
            if (!clients[i].active) {
                continue;
            }
            FD_SET(clients[i].fd, &read_fds);
            if (clients[i].fd > max_fd) {
                max_fd = clients[i].fd;
            }
        }

        if (select(max_fd + 1, &read_fds, NULL, NULL, NULL) < 0) {
            if (errno == EINTR) {
                continue;
            }
            perror("select");
            break;
        }

        if (FD_ISSET(server_fd, &read_fds)) {
            accept_client(server_fd, clients);
        }

        for (i = 0; i < MAX_CLIENTS; i++) {
            if (!clients[i].active) {
                continue;
            }
            if (FD_ISSET(clients[i].fd, &read_fds)) {
                handle_client_data(clients, retained_messages, i);
            }
        }
    }

    close(server_fd);
    return 0;
}
