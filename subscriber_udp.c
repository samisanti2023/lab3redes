#define _POSIX_C_SOURCE 200809L

/*
 * subscriber_udp.c
 *
 * Rol:
 *   Este programa representa a un suscriptor UDP. Crea un socket local,
 *   envia al broker uno o varios mensajes de suscripcion y luego queda
 *   esperando datagramas reenviados por el broker.
 *
 * Protocolo esperado:
 *   - hacia el broker: SUB <tema>
 *   - desde el broker: MSG <tema> <mensaje>
 */

#include <arpa/inet.h>
#include <netinet/in.h>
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
 *   - Imprime en stderr el formato correcto de invocacion.
 */
static void print_usage(const char *program_name) {
    fprintf(stderr, "Uso: %s <ip_broker> <puerto> <tema1> [tema2] [tema3] ...\n", program_name);
}

/*
 * main
 * ----
 * Argumentos esperados:
 *   argv[1] = ip_broker
 *   argv[2] = puerto
 *   argv[3..n] = temas
 *
 * Flujo:
 *   1. Valida argumentos.
 *   2. Crea un socket UDP local.
 *   3. Hace bind a un puerto efimero para poder recibir respuestas.
 *   4. Construye la direccion del broker.
 *   5. Envia un datagrama SUB por cada tema.
 *   6. Queda en un ciclo de recepcion con recvfrom.
 *
 * Salida:
 *   - Retorna 0 si finaliza limpiamente.
 *   - Retorna 1 si hay errores de argumentos o de red.
 */
int main(int argc, char *argv[]) {
    const char *ip;
    int port;
    int fd;
    struct sockaddr_in local_addr;
    struct sockaddr_in server_addr;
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

    fd = socket(AF_INET, SOCK_DGRAM, 0);
    if (fd < 0) {
        perror("socket");
        return 1;
    }

    memset(&local_addr, 0, sizeof(local_addr));
    local_addr.sin_family = AF_INET;
    local_addr.sin_addr.s_addr = htonl(INADDR_ANY);
    local_addr.sin_port = htons(0);

    if (bind(fd, (struct sockaddr *)&local_addr, sizeof(local_addr)) < 0) {
        perror("bind");
        close(fd);
        return 1;
    }

    memset(&server_addr, 0, sizeof(server_addr));
    server_addr.sin_family = AF_INET;
    server_addr.sin_port = htons((unsigned short)port);

    if (inet_pton(AF_INET, ip, &server_addr.sin_addr) <= 0) {
        perror("inet_pton");
        close(fd);
        return 1;
    }

    printf("Subscriber UDP listo y escuchando respuestas del broker %s:%d\n", ip, port);

    for (i = 3; i < argc; i++) {
        char out[BUFFER_SIZE];

        snprintf(out, sizeof(out), "SUB %s", argv[i]);
        if (sendto(fd,
                   out,
                   strlen(out),
                   0,
                   (struct sockaddr *)&server_addr,
                   sizeof(server_addr)) < 0) {
            perror("sendto");
            close(fd);
            return 1;
        }

        printf("Suscrito a: %s\n", argv[i]);
    }

    while (1) {
        char buffer[BUFFER_SIZE];
        ssize_t received;

        received = recvfrom(fd, buffer, sizeof(buffer) - 1, 0, NULL, NULL);
        if (received < 0) {
            perror("recvfrom");
            break;
        }

        buffer[received] = '\0';
        printf("%s\n", buffer);
        fflush(stdout);
    }

    close(fd);
    return 0;
}
