// Host stand-ins: flash windows as arrays (programming only clears bits, as real flash), a
// settable clock, and a two-layer built-in keymap.
#include "shim.h"
#include "flash.h"
#include <string.h>
#include <stdio.h>
uint8_t code_flash[65536];
uint8_t data_flash[2048];
int erases, programs;
static uint8_t *win(flash_window_t w){ return w==FLASH_DATA?data_flash:code_flash; }
void flash_read_into(flash_window_t w, uint16_t a, uint8_t *d, uint8_t n){ memcpy(d, win(w)+a, n); }
bool flash_matches(flash_window_t w, uint16_t a, const uint8_t *s, uint8_t n){ return memcmp(win(w)+a,s,n)==0; }
void flash_program_byte(flash_window_t w, uint16_t a, uint8_t v){ win(w)[a] &= v; programs++; }
void flash_program_from(flash_window_t w, uint16_t a, const uint8_t *s, uint8_t n){ for(int i=0;i<n;i++) flash_program_byte(w,a+i,s[i]); }
void flash_erase(flash_window_t w, uint16_t a){ memset(win(w)+(a&~0xFF),0xFF,256); erases++; }
uint32_t now_ms; bool usb_suspended;
uint32_t usb_uptime_ms(void){ return now_ms; }
int jump; void usb_via_request_jump(void){ jump=1; }
#include "keycodes.h"
const uint16_t keymaps[][6][18] = { [0] = { { KC_ESC, KC_A } }, [1] = { { KC_TRNS, KC_B } } };
const uint8_t keymap_layer_count = 2;
void via_custom_value_command(uint8_t *d){ d[0]=0xFF; }
