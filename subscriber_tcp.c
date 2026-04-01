#define _POSIX_C_SOURCE 200809L

/*
 * subscriber_tcp.c
 *
 * Rol:
 *   Este programa representa a un suscriptor TCP. Se conecta al broker,
 *   envia una o varias solicitudes de suscripcion y permanece leyendo
 *   mensajes redistribuidos por el broker.
 *
 * Protocolo esperado:
 *   - hacia el broker: SUB <tema>\n
 *   - desde el broker: MSG <tema> <mensaje>\n
 */

#include <arpa/inet.h>
#include <netinet/in.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

#define BUFFER_SIZE 1024

/*
 * print_usage
 * -----------
 * Entrada:
 *   - program_name: nombre del ejecutable.
 *
 * Salida:
 *   - Imprime en stderr el uso correcto del programa.
 */
static void print_usage(const char *program_name) {
    fprintf(stderr, "Uso: %s <ip_broker> <puerto> <tema1> [tema2] [tema3] ...\n", program_name);
}

/*
 * connect_to_server
 * -----------------
 * Entrada:
 *   - ip: direccion IPv4 del broker.
 *   - port: puerto TCP del broker.
 *
 * Salida:
 *   - Descriptor de socket conectado si la operacion termina bien.
 *   - -1 si ocurre un error.
 *
 * Uso:
 *   Encapsula la secuencia socket + inet_pton + connect.
 */
static int connect_to_server(const char *ip, int port) {
    int fd;
    struct sockaddr_in server_addr;

    fd = socket(AF_INET, SOCK_STREAM, 0);
    if (fd < 0) {
        perror("socket");
        return -1;
    }

    memset(&server_addr, 0, sizeof(server_addr));
    server_addr.sin_family = AF_INET;
    server_addr.sin_port = htons((unsigned short)port);

    if (inet_pton(AF_INET, ip, &server_addr.sin_addr) <= 0) {
        perror("inet_pton");
        close(fd);
        return -1;
    }

    if (connect(fd, (struct sockaddr *)&server_addr, sizeof(server_addr)) < 0) {
        perror("connect");
        close(fd);
        return -1;
    }

    return fd;
}

/*
 * send_all
 * --------
 * Entrada:
 *   - fd: descriptor del socket TCP.
 *   - data: mensaje a enviar, terminado en '\0'.
 *
 * Salida:
 *   - 0 si todos los bytes se enviaron.
 *   - -1 si ocurre un error durante el envio.
 *
 * Motivo:
 *   Como TCP puede aceptar envios parciales, esta rutina insiste hasta
 *   completar todo el mensaje de suscripcion.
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
 * main
 * ----
 * Argumentos esperados:
 *   argv[1] = ip_broker
 *   argv[2] = puerto
 *   argv[3..n] = uno o varios temas
 *
 * Flujo:
 *   1. Valida argumentos y puerto.
 *   2. Se conecta al broker TCP.
 *   3. Envia una linea SUB por cada tema indicado.
 *   4. Entra en un ciclo de recepcion indefinido.
 *   5. Imprime en pantalla todo lo que el broker reenvia.
 *
 * Salida:
 *   - Retorna 0 si termina de forma limpia.
 *   - Retorna 1 si hay errores de argumentos, conexion o envio.
 */
int main(int argc, char *argv[]) {
    const char *ip;
    int port;
    int fd;
    int i;

    if (argc < 4) {
        print_usage(argv[0]);
        return 1;
    }

    ip = argv[1];
    port = atoi(argv[2]);
    if (port <= 0) {
        print_usage(argv[0]);
        return 1;
    }

    fd = connect_to_server(ip, port);
    if (fd < 0) {
        return 1;
    }

    signal(SIGPIPE, SIG_IGN);

    printf("Subscriber TCP conectado al broker %s:%d\n", ip, port);

    for (i = 3; i < argc; i++) {
        char out[BUFFER_SIZE];

        snprintf(out, sizeof(out), "SUB %s\n", argv[i]);
        if (send_all(fd, out) < 0) {
            perror("send");
            close(fd);
            return 1;
        }

        printf("Suscrito a: %s\n", argv[i]);
    }

    while (1) {
        char buffer[BUFFER_SIZE];
        ssize_t received;

        received = recv(fd, buffer, sizeof(buffer) - 1, 0);
        if (received <= 0) {
            printf("Conexion cerrada por el broker\n");
            break;
        }

        buffer[received] = '\0';
        printf("%s", buffer);
        fflush(stdout);
    }

    close(fd);
    return 0;
}
