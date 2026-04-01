#define _POSIX_C_SOURCE 200809L

/*
 * publisher_udp.c
 *
 * Rol:
 *   Este programa actua como publicador UDP. A diferencia de TCP,
 *   no mantiene una conexion persistente con el broker; simplemente
 *   envia datagramas al socket UDP del broker.
 *
 * Protocolo esperado:
 *   PUB <tema> <mensaje>
 */

#include <arpa/inet.h>
#include <netinet/in.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <time.h>
#include <unistd.h>

#define BUFFER_SIZE 1024
#define DEFAULT_MESSAGES 10
#define DEFAULT_DELAY_MS 1000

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
    fprintf(stderr,
            "Uso: %s <ip_broker> <puerto> <tema> <nombre_publicador> [cantidad] [delay_ms]\n",
            program_name);
}

/*
 * wait_ms
 * -------
 * Entrada:
 *   - delay_ms: tiempo de espera en milisegundos.
 *
 * Salida:
 *   - No retorna valor.
 *
 * Uso:
 *   Introduce una pausa entre datagramas consecutivos para que el flujo
 *   de eventos sea visible y controlable durante las pruebas.
 */
static void wait_ms(int delay_ms) {
    struct timespec ts;

    ts.tv_sec = delay_ms / 1000;
    ts.tv_nsec = (long)(delay_ms % 1000) * 1000000L;
    nanosleep(&ts, NULL);
}

/*
 * main
 * ----
 * Argumentos esperados:
 *   argv[1] = ip_broker
 *   argv[2] = puerto
 *   argv[3] = tema
 *   argv[4] = nombre_publicador
 *   argv[5] = cantidad de mensajes (opcional)
 *   argv[6] = delay entre mensajes en ms (opcional)
 *
 * Flujo:
 *   1. Valida los argumentos.
 *   2. Crea un socket UDP.
 *   3. Construye la direccion del broker.
 *   4. Envia varios datagramas "PUB <tema> <publicador>: evento <n>".
 *   5. Cierra el socket y termina.
 *
 * Salida:
 *   - Retorna 0 si todos los datagramas se enviaron correctamente.
 *   - Retorna 1 si hay errores de argumentos o de red.
 */
int main(int argc, char *argv[]) {
    const char *ip;
    int port;
    const char *topic;
    const char *publisher_name;
    int message_count = DEFAULT_MESSAGES;
    int delay_ms = DEFAULT_DELAY_MS;
    int fd;
    struct sockaddr_in server_addr;
    int i;

    if (argc < 5 || argc > 7) {
        print_usage(argv[0]);
        return 1;
    }

    ip = argv[1];
    port = atoi(argv[2]);
    topic = argv[3];
    publisher_name = argv[4];

    if (argc >= 6) {
        message_count = atoi(argv[5]);
    }
    if (argc == 7) {
        delay_ms = atoi(argv[6]);
    }

    if (port <= 0 || message_count <= 0 || delay_ms < 0) {
        print_usage(argv[0]);
        return 1;
    }

    fd = socket(AF_INET, SOCK_DGRAM, 0);
    if (fd < 0) {
        perror("socket");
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

    printf("Publisher UDP enviando a %s:%d\n", ip, port);

    for (i = 1; i <= message_count; i++) {
        char out[BUFFER_SIZE];

        snprintf(out,
                 sizeof(out),
                 "PUB %s %s: evento %d",
                 topic,
                 publisher_name,
                 i);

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

        printf("Enviado: %s\n", out);
        wait_ms(delay_ms);
    }

    close(fd);
    return 0;
}
