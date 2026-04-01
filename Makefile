CC = gcc
CFLAGS = -Wall -Wextra -std=c11 -O2

TARGETS = broker_tcp publisher_tcp subscriber_tcp broker_udp publisher_udp subscriber_udp
ASM_SOURCES = broker_tcp_asm.s publisher_tcp_asm.s subscriber_tcp_asm.s broker_udp_asm.s publisher_udp_asm.s subscriber_udp_asm.s
ASM_TARGETS = broker_tcp_asm publisher_tcp_asm subscriber_tcp_asm broker_udp_asm publisher_udp_asm subscriber_udp_asm

all: $(TARGETS)
asm: $(ASM_TARGETS)
asm-sources: $(ASM_SOURCES)

broker_tcp: broker_tcp.c
	$(CC) $(CFLAGS) -o $@ $<

publisher_tcp: publisher_tcp.c
	$(CC) $(CFLAGS) -o $@ $<

subscriber_tcp: subscriber_tcp.c
	$(CC) $(CFLAGS) -o $@ $<

broker_udp: broker_udp.c
	$(CC) $(CFLAGS) -o $@ $<

publisher_udp: publisher_udp.c
	$(CC) $(CFLAGS) -o $@ $<

subscriber_udp: subscriber_udp.c
	$(CC) $(CFLAGS) -o $@ $<

%_asm.s: %.c
	$(CC) $(CFLAGS) -S -o $@ $<

%_asm: %_asm.s
	$(CC) -o $@ $<

clean:
	rm -f $(TARGETS) $(ASM_TARGETS)
