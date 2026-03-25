#define _POSIX_C_SOURCE 200809L

#include <arpa/inet.h>
#include <netinet/in.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

#define BUFFER_SIZE 1024

static void print_usage(const char *program_name) {
    fprintf(stderr, "Uso: %s <ip_broker> <puerto> <tema1> [tema2] [tema3] ...\n", program_name);
}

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
