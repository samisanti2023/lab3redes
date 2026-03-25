#define _POSIX_C_SOURCE 200809L

#include <arpa/inet.h>
#include <netinet/in.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

#define MAX_SUBSCRIBERS 64
#define MAX_TOPICS_PER_SUBSCRIBER 16
#define MAX_TOPIC_LEN 64
#define BUFFER_SIZE 1024

typedef struct {
    int active;
    struct sockaddr_in addr;
    int topic_count;
    char topics[MAX_TOPICS_PER_SUBSCRIBER][MAX_TOPIC_LEN];
} Subscriber;

static void print_usage(const char *program_name) {
    fprintf(stderr, "Uso: %s <puerto>\n", program_name);
}

static void trim_line(char *line) {
    size_t len = strlen(line);
    while (len > 0 && (line[len - 1] == '\n' || line[len - 1] == '\r')) {
        line[len - 1] = '\0';
        len--;
    }
}

static int same_client(const struct sockaddr_in *a, const struct sockaddr_in *b) {
    return a->sin_port == b->sin_port && a->sin_addr.s_addr == b->sin_addr.s_addr;
}

static int same_topic(const char *a, const char *b) {
    return strcmp(a, b) == 0;
}

static int has_topic(const Subscriber *subscriber, const char *topic) {
    int i;
    for (i = 0; i < subscriber->topic_count; i++) {
        if (same_topic(subscriber->topics[i], topic)) {
            return 1;
        }
    }
    return 0;
}

static int find_subscriber(Subscriber subscribers[], const struct sockaddr_in *addr) {
    int i;
    for (i = 0; i < MAX_SUBSCRIBERS; i++) {
        if (subscribers[i].active && same_client(&subscribers[i].addr, addr)) {
            return i;
        }
    }
    return -1;
}

static int create_subscriber(Subscriber subscribers[], const struct sockaddr_in *addr) {
    int i;
    for (i = 0; i < MAX_SUBSCRIBERS; i++) {
        if (!subscribers[i].active) {
            subscribers[i].active = 1;
            subscribers[i].addr = *addr;
            subscribers[i].topic_count = 0;
            return i;
        }
    }
    return -1;
}

static void add_topic(Subscriber *subscriber, const char *topic) {
    if (subscriber->topic_count >= MAX_TOPICS_PER_SUBSCRIBER) {
        return;
    }
    if (has_topic(subscriber, topic)) {
        return;
    }

    strncpy(subscriber->topics[subscriber->topic_count], topic, MAX_TOPIC_LEN - 1);
    subscriber->topics[subscriber->topic_count][MAX_TOPIC_LEN - 1] = '\0';
    subscriber->topic_count++;
}

static void forward_message(int server_fd,
                            Subscriber subscribers[],
                            const char *topic,
                            const char *message) {
    char out[BUFFER_SIZE];
    int i;

    snprintf(out, sizeof(out), "MSG %s %s", topic, message);

    for (i = 0; i < MAX_SUBSCRIBERS; i++) {
        if (!subscribers[i].active) {
            continue;
        }
        if (!has_topic(&subscribers[i], topic)) {
            continue;
        }

        sendto(server_fd,
               out,
               strlen(out),
               0,
               (struct sockaddr *)&subscribers[i].addr,
               sizeof(subscribers[i].addr));
    }
}

static void send_reply(int server_fd, const struct sockaddr_in *addr, const char *message) {
    sendto(server_fd, message, strlen(message), 0, (const struct sockaddr *)addr, sizeof(*addr));
}

int main(int argc, char *argv[]) {
    int port;
    int server_fd;
    struct sockaddr_in server_addr;
    Subscriber subscribers[MAX_SUBSCRIBERS];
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

    for (i = 0; i < MAX_SUBSCRIBERS; i++) {
        subscribers[i].active = 0;
        subscribers[i].topic_count = 0;
    }

    server_fd = socket(AF_INET, SOCK_DGRAM, 0);
    if (server_fd < 0) {
        perror("socket");
        return 1;
    }

    memset(&server_addr, 0, sizeof(server_addr));
    server_addr.sin_family = AF_INET;
    server_addr.sin_addr.s_addr = htonl(INADDR_ANY);
    server_addr.sin_port = htons((unsigned short)port);

    if (bind(server_fd, (struct sockaddr *)&server_addr, sizeof(server_addr)) < 0) {
        perror("bind");
        close(server_fd);
        return 1;
    }

    printf("UDP broker escuchando en el puerto %d\n", port);

    while (1) {
        char buffer[BUFFER_SIZE];
        struct sockaddr_in source_addr;
        socklen_t source_len = sizeof(source_addr);
        ssize_t received;

        received = recvfrom(server_fd,
                            buffer,
                            sizeof(buffer) - 1,
                            0,
                            (struct sockaddr *)&source_addr,
                            &source_len);
        if (received < 0) {
            perror("recvfrom");
            continue;
        }

        buffer[received] = '\0';
        trim_line(buffer);

        if (strncmp(buffer, "SUB ", 4) == 0) {
            char *topic = buffer + 4;
            int index = find_subscriber(subscribers, &source_addr);

            if (topic[0] == '\0') {
                send_reply(server_fd, &source_addr, "ERR tema invalido");
                continue;
            }

            if (index < 0) {
                index = create_subscriber(subscribers, &source_addr);
            }

            if (index < 0) {
                send_reply(server_fd, &source_addr, "ERR broker lleno");
                continue;
            }

            add_topic(&subscribers[index], topic);
            printf("UDP broker: %s:%d suscrito a %s\n",
                   inet_ntoa(source_addr.sin_addr),
                   ntohs(source_addr.sin_port),
                   topic);
            continue;
        }

        if (strncmp(buffer, "PUB ", 4) == 0) {
            char *topic = buffer + 4;
            char *separator = strchr(topic, ' ');

            if (separator == NULL) {
                send_reply(server_fd, &source_addr, "ERR formato PUB");
                continue;
            }

            *separator = '\0';
            separator++;

            if (topic[0] == '\0' || separator[0] == '\0') {
                send_reply(server_fd, &source_addr, "ERR formato PUB");
                continue;
            }

            printf("UDP broker: tema=%s mensaje=%s\n", topic, separator);
            forward_message(server_fd, subscribers, topic, separator);
            continue;
        }

        send_reply(server_fd, &source_addr, "ERR comando desconocido");
    }

    close(server_fd);
    return 0;
}
