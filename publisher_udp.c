#define _POSIX_C_SOURCE 200809L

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

static void print_usage(const char *program_name) {
    fprintf(stderr,
            "Uso: %s <ip_broker> <puerto> <tema> <nombre_publicador> [cantidad] [delay_ms]\n",
            program_name);
}

static void wait_ms(int delay_ms) {
    struct timespec ts;

    ts.tv_sec = delay_ms / 1000;
    ts.tv_nsec = (long)(delay_ms % 1000) * 1000000L;
    nanosleep(&ts, NULL);
}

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
