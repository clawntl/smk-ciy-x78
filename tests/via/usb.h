// Stand-in for SMK's usb.h: the VIA code only needs the clock and the bootloader request.
#pragma once
#include <stdint.h>
#include <stdbool.h>
uint32_t usb_uptime_ms(void);
extern bool usb_suspended;
void usb_via_request_jump(void);
