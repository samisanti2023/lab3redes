# Laboratorio 3 - Publicacion / Suscripcion con TCP, UDP y version assembler

## Descripcion general

Este repositorio implementa un sistema de publicacion-suscripcion para noticias deportivas en tiempo real.
El sistema tiene tres roles:

- `broker`: recibe mensajes de los publicadores y los redistribuye a los suscriptores correctos
- `publisher`: genera eventos para un tema especifico
- `subscriber`: se suscribe a uno o varios temas y muestra los eventos recibidos

El proyecto incluye dos variantes funcionales del mismo sistema:

- una implementacion en C usando sockets TCP
- una implementacion en C usando sockets UDP

Adicionalmente, el repositorio incluye una version assembler x86-64 para Linux generada a partir del codigo C actual, sin eliminar los archivos fuente originales.

## Objetivo tecnico

El objetivo del laboratorio es comparar el comportamiento de TCP y UDP en un escenario de publicacion-suscripcion:

- con TCP, los clientes mantienen una conexion persistente con el broker
- con UDP, cada mensaje viaja como un datagrama independiente
- en ambos casos el broker distribuye los mensajes a los suscriptores del tema correcto

## Estructura del repositorio

- `broker_tcp.c`: broker basado en sockets TCP
- `publisher_tcp.c`: publicador TCP
- `subscriber_tcp.c`: suscriptor TCP
- `broker_udp.c`: broker basado en sockets UDP
- `publisher_udp.c`: publicador UDP
- `subscriber_udp.c`: suscriptor UDP
- `Makefile`: reglas de compilacion para las versiones C y assembler
- `*_asm.s`: archivos assembler x86-64 generados a partir de los `.c`

## Arquitectura y flujo del sistema

### 1. Flujo general

1. El broker abre un puerto y queda escuchando.
2. Cada subscriber le informa al broker a que temas quiere suscribirse.
3. Cada publisher envia mensajes asociados a un tema.
4. El broker decide a que subscribers reenviar cada mensaje.

### 2. Como funciona TCP en este proyecto

- El broker crea un socket `SOCK_STREAM`, hace `bind`, `listen` y luego acepta conexiones con `accept`.
- Cada subscriber TCP se conecta al broker y envia una o varias lineas con el formato `SUB <tema>`.
- Cada publisher TCP se conecta al broker y envia lineas con el formato `PUB <tema> <mensaje>`.
- El broker usa `select` para vigilar el socket de escucha y los sockets de clientes simultaneamente.
- Cuando un mensaje llega, el broker lo reenvia a los subscribers interesados con el formato `MSG <tema> <mensaje>`.
- En la implementacion actual, el broker TCP tambien conserva mensajes recientes por tema y los entrega a subscribers tardios.

### 3. Como funciona UDP en este proyecto

- El broker crea un socket `SOCK_DGRAM` y queda asociado a un puerto con `bind`.
- Cada subscriber UDP envia datagramas `SUB <tema>` al broker.
- El broker aprende la direccion IP y el puerto del subscriber a partir del `recvfrom`.
- Cada publisher UDP envia datagramas `PUB <tema> <mensaje>`.
- El broker reenvia con `sendto` solo a los subscribers que registraron ese tema.
- En UDP no existe conexion persistente; todo depende de datagramas independientes.

## Protocolo de aplicacion

### Mensajes desde subscriber hacia broker

- `SUB <tema>`

Ejemplo:

```text
SUB partido1
```

### Mensajes desde publisher hacia broker

- `PUB <tema> <mensaje>`

Ejemplo:

```text
PUB partido1 periodistaA: evento 3
```

### Mensajes desde broker hacia subscriber

- `MSG <tema> <mensaje>`

Ejemplo:

```text
MSG partido1 periodistaA: evento 3
```

### Respuestas de control

En TCP el broker puede responder, por ejemplo:

- `OK SUB`
- `ERR tema invalido`
- `ERR formato PUB`
- `ERR broker lleno`

## Librerias, headers y llamadas del sistema utilizadas

Este proyecto no usa librerias externas de sockets. Usa headers estandar de C y headers POSIX / BSD sockets disponibles en Linux.

### Headers principales

- `stdio.h`: `printf`, `fprintf`, `snprintf`, `perror`
- `stdlib.h`: `atoi`
- `string.h`: `strlen`, `strcmp`, `strncmp`, `strchr`, `strncpy`, `memcpy`, `memmove`, `memset`
- `unistd.h`: `close`
- `signal.h`: `signal`, `SIGPIPE`
- `time.h`: `nanosleep`
- `errno.h`: manejo de errores interrumpidos por senal en `select`
- `sys/socket.h`: `socket`, `bind`, `listen`, `accept`, `connect`, `send`, `recv`, `sendto`, `recvfrom`, `setsockopt`
- `sys/select.h`: `select`, `fd_set`, `FD_SET`, `FD_ZERO`, `FD_ISSET`
- `netinet/in.h`: `sockaddr_in`, `htons`, `htonl`, `ntohs`, `INADDR_ANY`
- `arpa/inet.h`: `inet_pton`, `inet_ntoa`

### Funcion de cada grupo de llamadas

- Creacion y configuracion de sockets:
  `socket`, `setsockopt`, `bind`, `listen`, `accept`, `connect`
- Envio y recepcion de datos:
  `send`, `recv`, `sendto`, `recvfrom`
- Conversion de direcciones y puertos:
  `inet_pton`, `inet_ntoa`, `htons`, `htonl`, `ntohs`
- Control de espera y multiplexacion:
  `select`, `nanosleep`
- Cierre y manejo de errores:
  `close`, `perror`, `signal`

### Uso por archivo

- `broker_tcp.c`:
  `socket`, `setsockopt`, `bind`, `listen`, `accept`, `select`, `send`, `recv`, `close`, `inet_ntoa`, `htons`, `htonl`, `signal`
- `publisher_tcp.c`:
  `socket`, `connect`, `send`, `close`, `inet_pton`, `htons`, `nanosleep`, `signal`
- `subscriber_tcp.c`:
  `socket`, `connect`, `send`, `recv`, `close`, `inet_pton`, `htons`, `signal`
- `broker_udp.c`:
  `socket`, `bind`, `recvfrom`, `sendto`, `close`, `inet_ntoa`, `htons`, `htonl`
- `publisher_udp.c`:
  `socket`, `sendto`, `close`, `inet_pton`, `htons`, `nanosleep`
- `subscriber_udp.c`:
  `socket`, `bind`, `sendto`, `recvfrom`, `close`, `inet_pton`, `htons`, `htonl`

## Tipos de datos y estructuras importantes

### `Client` en `broker_tcp.c`

Representa a un cliente TCP conectado al broker.

- `active`: indica si la entrada esta en uso
- `fd`: descriptor del socket del cliente
- `topic_count`: numero de temas registrados para ese cliente
- `topics`: arreglo fijo con los temas suscritos
- `buffer`: acumulador para reconstruir lineas TCP completas
- `buffer_len`: cantidad actual de bytes validos dentro de `buffer`
- `addr`: direccion remota del cliente

### `RetainedMessage` en `broker_tcp.c`

Representa un mensaje retenido por el broker TCP para poder reenviarlo despues a subscribers tardios.

- `active`: indica si la posicion del arreglo contiene un mensaje valido
- `topic`: tema asociado al mensaje
- `message`: contenido del mensaje

### `Subscriber` en `broker_udp.c`

Representa a un subscriber UDP conocido por el broker.

- `active`: indica si la posicion esta ocupada
- `addr`: IP y puerto desde donde llego la suscripcion
- `topic_count`: cantidad de temas registrados
- `topics`: temas suscritos para esa direccion

## Requisitos del entorno

La compilacion y la ejecucion del proyecto se realizan en Linux o WSL.

### Herramientas necesarias

- `gcc`
- `make`

En Ubuntu / WSL:

```bash
sudo apt update
sudo apt install build-essential
```

## Compilacion

### Compilar las versiones en C

```bash
make
```

Esto genera:

- `broker_tcp`
- `publisher_tcp`
- `subscriber_tcp`
- `broker_udp`
- `publisher_udp`
- `subscriber_udp`

### Generar los archivos assembler

```bash
make asm-sources
```

Esto genera:

- `broker_tcp_asm.s`
- `publisher_tcp_asm.s`
- `subscriber_tcp_asm.s`
- `broker_udp_asm.s`
- `publisher_udp_asm.s`
- `subscriber_udp_asm.s`

### Compilar los ejecutables assembler

```bash
make asm
```

Esto genera:

- `broker_tcp_asm`
- `publisher_tcp_asm`
- `subscriber_tcp_asm`
- `broker_udp_asm`
- `publisher_udp_asm`
- `subscriber_udp_asm`

### Limpiar binarios

```bash
make clean
```

## Como ejecutar el proyecto manualmente

Los ejemplos siguientes asumen la ubicacion previa en la carpeta del proyecto:

```bash
cd /mnt/c/Users/samis/Downloads/redesLab3Code
```

## Ejecucion de prueba TCP en C

La prueba utiliza 5 terminales.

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

### Resultado esperado en TCP

- El subscriber de `partido1` solo recibe mensajes de `partido1`
- El subscriber de `partido1 partido2` recibe mensajes de ambos temas
- Los publishers terminan solos despues de enviar la cantidad configurada
- El broker permanece escuchando hasta su interrupcion con `Ctrl + C`

## Ejecucion de prueba UDP en C

La prueba utiliza otras 5 terminales.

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

### Resultado esperado en UDP

- El subscriber de `partido1` solo recibe mensajes de `partido1`
- El subscriber de `partido1 partido2` recibe mensajes de ambos temas
- Como UDP no mantiene conexion, el broker identifica a cada subscriber por su IP y puerto

## Ejecucion de prueba usando los binarios assembler

La ejecucion es la misma; solo cambia el nombre del binario.

### TCP assembler

```bash
./broker_tcp_asm 5000
./subscriber_tcp_asm 127.0.0.1 5000 partido1
./subscriber_tcp_asm 127.0.0.1 5000 partido1 partido2
./publisher_tcp_asm 127.0.0.1 5000 partido1 periodistaA 10 1000
./publisher_tcp_asm 127.0.0.1 5000 partido2 periodistaB 10 1000
```

### UDP assembler

```bash
./broker_udp_asm 6000
./subscriber_udp_asm 127.0.0.1 6000 partido1
./subscriber_udp_asm 127.0.0.1 6000 partido1 partido2
./publisher_udp_asm 127.0.0.1 6000 partido1 periodistaA 10 1000
./publisher_udp_asm 127.0.0.1 6000 partido2 periodistaB 10 1000
```

## Parametros de entrada de cada programa

### `broker_tcp`

```text
./broker_tcp <puerto>
```

- `puerto`: puerto local donde el broker queda escuchando conexiones TCP

### `publisher_tcp`

```text
./publisher_tcp <ip_broker> <puerto> <tema> <nombre_publicador> [cantidad] [delay_ms]
```

- `ip_broker`: IP del broker
- `puerto`: puerto TCP del broker
- `tema`: tema o partido al que pertenecen los eventos
- `nombre_publicador`: identificador textual del publisher
- `cantidad`: numero de mensajes a enviar; por defecto `10`
- `delay_ms`: pausa entre mensajes en milisegundos; por defecto `1000`

### `subscriber_tcp`

```text
./subscriber_tcp <ip_broker> <puerto> <tema1> [tema2] [tema3] ...
```

- `ip_broker`: IP del broker
- `puerto`: puerto TCP del broker
- `temaX`: uno o varios temas a suscribir

### `broker_udp`

```text
./broker_udp <puerto>
```

- `puerto`: puerto UDP donde el broker espera datagramas

### `publisher_udp`

```text
./publisher_udp <ip_broker> <puerto> <tema> <nombre_publicador> [cantidad] [delay_ms]
```

Los parametros tienen el mismo significado que en TCP, pero los mensajes viajan por UDP.

### `subscriber_udp`

```text
./subscriber_udp <ip_broker> <puerto> <tema1> [tema2] [tema3] ...
```

Los parametros tienen el mismo significado que en TCP, pero las suscripciones y recepciones viajan por UDP.

## Resumen del comportamiento de cada archivo fuente

### `broker_tcp.c`

- administra multiples conexiones simultaneas con `select`
- registra temas por cliente
- recibe lineas `SUB` y `PUB`
- reenvia mensajes a los subscribers correctos
- conserva mensajes retenidos por tema

### `publisher_tcp.c`

- abre una conexion TCP hacia el broker
- construye mensajes `PUB`
- envia una cantidad configurable de eventos con una pausa entre cada uno

### `subscriber_tcp.c`

- abre una conexion TCP hacia el broker
- registra uno o varios temas con mensajes `SUB`
- queda escuchando indefinidamente los mensajes del broker

### `broker_udp.c`

- escucha datagramas UDP en un puerto fijo
- asocia cada subscriber con una direccion IP/puerto
- reenvia solo a quienes estan suscritos al tema

### `publisher_udp.c`

- envia datagramas `PUB` hacia el broker UDP
- no necesita mantener una conexion persistente

### `subscriber_udp.c`

- abre un socket UDP local
- envia datagramas `SUB`
- queda esperando datagramas `MSG`

## Como verificar sockets y trafico

La inspeccion de sockets puede realizarse con:

### TCP

```bash
ss -ltnp | grep 5000
ss -tnp | grep 5000
```

### UDP

```bash
ss -lunp | grep 6000
ss -unp | grep 6000
```

## Captura en Wireshark

Filtros de captura:

- `tcp.port == 5000`
- `udp.port == 6000`

Archivos de captura del entregable:

- `tcp_pubsub.pcap`
- `udp_pubsub.pcap`

## Estado funcional del proyecto

Se verifico que:

- las versiones en C compilan y ejecutan correctamente en WSL
- las versiones assembler generadas tambien compilan y ejecutan correctamente
- TCP enruta mensajes por tema
- UDP enruta mensajes por tema
- el broker TCP entrega mensajes retenidos a subscribers tardios

## Observaciones y limites actuales

- El proyecto usa arreglos fijos; no hay memoria dinamica.
- No hay hilos; la concurrencia en TCP se resuelve con `select`.
- El broker TCP y el broker UDP no implementan autenticacion ni cifrado.
- Hay warnings de compilacion por posible truncamiento de buffers, pero las pruebas funcionales basicas pasaron correctamente.

## Cierre de procesos

- `publisher_*` termina solo despues de enviar los mensajes
- `broker_*` y `subscriber_*` quedan activos hasta interrumpirlos con `Ctrl + C`

## Nota sobre la version assembler

Los archivos `.s` corresponden a assembler x86-64 para Linux generado desde el codigo C actual.
Se mantienen en el repositorio para apoyar la entrega sin eliminar la implementacion original en C.
