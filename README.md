# Laboratorio 3 - Publicacion/Suscripcion con TCP y UDP

Este proyecto implementa un sistema simple de publicacion-suscripcion en C usando sockets POSIX.

## Archivos

- `broker_tcp.c`
- `publisher_tcp.c`
- `subscriber_tcp.c`
- `broker_udp.c`
- `publisher_udp.c`
- `subscriber_udp.c`
- `Makefile`

## Idea de diseno

La implementacion se hizo con la menor cantidad posible de componentes:

- Sin hilos.
- Sin memoria dinamica.
- Sin librerias externas.
- Arreglos fijos para clientes, suscriptores y temas.
- Protocolo de texto facil de leer y facil de portar a assembler.

## Protocolo de mensajes

### TCP

Cada mensaje viaja como una linea terminada en `\n`.

- Suscripcion: `SUB <tema>`
- Publicacion: `PUB <tema> <mensaje>`
- Entrega del broker al subscriber: `MSG <tema> <mensaje>`

### UDP

Se usa el mismo formato logico, pero cada mensaje viaja en un datagrama:

- Suscripcion: `SUB <tema>`
- Publicacion: `PUB <tema> <mensaje>`
- Entrega del broker al subscriber: `MSG <tema> <mensaje>`

## Compilacion

En Linux:

```bash
make
```

Si no quieres usar `make`:

```bash
gcc -Wall -Wextra -std=c11 -O2 -o broker_tcp broker_tcp.c
gcc -Wall -Wextra -std=c11 -O2 -o publisher_tcp publisher_tcp.c
gcc -Wall -Wextra -std=c11 -O2 -o subscriber_tcp subscriber_tcp.c
gcc -Wall -Wextra -std=c11 -O2 -o broker_udp broker_udp.c
gcc -Wall -Wextra -std=c11 -O2 -o publisher_udp publisher_udp.c
gcc -Wall -Wextra -std=c11 -O2 -o subscriber_udp subscriber_udp.c
```

## Ejecucion de prueba TCP

Terminal 1:

```bash
./broker_tcp 5000
```

Terminal 2:

```bash
./subscriber_tcp 127.0.0.1 5000 partido1
```

Terminal 3:

```bash
./subscriber_tcp 127.0.0.1 5000 partido1 partido2
```

Terminal 4:

```bash
./publisher_tcp 127.0.0.1 5000 partido1 periodistaA 10 1000
```

Terminal 5:

```bash
./publisher_tcp 127.0.0.1 5000 partido2 periodistaB 10 1000
```

## Ejecucion de prueba UDP

Terminal 1:

```bash
./broker_udp 6000
```

Terminal 2:

```bash
./subscriber_udp 127.0.0.1 6000 partido1
```

Terminal 3:

```bash
./subscriber_udp 127.0.0.1 6000 partido1 partido2
```

Terminal 4:

```bash
./publisher_udp 127.0.0.1 6000 partido1 periodistaA 10 1000
```

Terminal 5:

```bash
./publisher_udp 127.0.0.1 6000 partido2 periodistaB 10 1000
```

## Notas utiles para el informe

- En TCP el broker maneja un socket de escucha y un socket por cliente conectado.
- En TCP los subscribers deben quedarse conectados para seguir recibiendo mensajes.
- En UDP no hay conexion; el broker aprende la direccion del subscriber cuando recibe `SUB`.
- Cada publisher envia por defecto 10 mensajes, para cumplir rapido el requerimiento del laboratorio.
- Para Wireshark puedes filtrar por `tcp.port == 5000` o `udp.port == 6000`.
