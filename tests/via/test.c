// Tests for SMK's VIA command handling and the keymap store, run on the build machine
// against the patched sources. See run.sh.
#include "shim.h"
#include "via.h"
#include "dynamic_keymap.h"
#include "keycodes.h"
#include <stdio.h>
#include <string.h>
#include <assert.h>
extern uint8_t code_flash[], data_flash[]; extern int erases, programs; extern uint32_t now_ms; extern int jump;
static uint8_t m[32];
static void cmd(const uint8_t *b, int n){ memset(m,0,32); memcpy(m,b,n); via_process(m); }
int main(void){
  memset(code_flash,0x12,65536); memset(data_flash,0xFF,2048);
  dynamic_keymap_init();
  cmd((uint8_t[]){1},1); assert(m[0]==1 && m[1]==0 && m[2]==12);
  cmd((uint8_t[]){0x11},1); assert(m[1]==4);
  cmd((uint8_t[]){4,0,0,0},4); assert((m[4]<<8|m[5])==KC_ESC);
  cmd((uint8_t[]){4,1,0,1},4); assert((m[4]<<8|m[5])==KC_B);
  cmd((uint8_t[]){4,1,0,0},4); assert((m[4]<<8|m[5])==KC_TRNS);
  cmd((uint8_t[]){4,3,5,17},4); assert((m[4]<<8|m[5])==KC_TRNS);
  cmd((uint8_t[]){4,0,6,0},4); assert((m[4]<<8|m[5])==KC_NO);
  // set, then the store is written only after a second of quiet
  cmd((uint8_t[]){5,2,1,2,0x7E,0x03},6);
  assert(dynamic_keymap_get_keycode(2,1,2)==0x7E03);
  now_ms=500; dynamic_keymap_task(); assert(erases==0);
  now_ms=1100; dynamic_keymap_task(); assert(erases==1);
  dynamic_keymap_task(); assert(erases==1);
  // buffer read of layer 2 position (1,2) at offset ((2*6+1)*18+2)*2
  uint16_t off=((2*6+1)*18+2)*2;
  cmd((uint8_t[]){0x12,off>>8,off&0xFF,4},4); assert(m[4]==0x7E && m[5]==0x03);
  // reload from the store
  dynamic_keymap_init(); assert(dynamic_keymap_get_keycode(2,1,2)==0x7E03 && dynamic_keymap_get_keycode(0,0,0)==KC_ESC);
  // corrupt layer 2's checksum -> defaults
  data_flash[0x600+4+216]^=1; dynamic_keymap_init(); assert(dynamic_keymap_get_keycode(2,1,2)==KC_TRNS);
  // set buffer across a layer boundary marks both
  uint16_t b=216*1-2; erases=0;
  cmd((uint8_t[]){0x13,b>>8,b&0xFF,4,0,4,0,5},8);
  assert(dynamic_keymap_get_keycode(0,5,17)==4 && dynamic_keymap_get_keycode(1,0,0)==5);
  now_ms=5000; for(int i=0;i<8;i++) dynamic_keymap_task(); assert(erases==2);
  // reset
  cmd((uint8_t[]){6},1); assert(dynamic_keymap_get_keycode(1,0,0)==KC_TRNS);
  // unknown
  cmd((uint8_t[]){0x55},1); assert(m[0]==0xFF);
  cmd((uint8_t[]){2,4},2); assert(m[0]==2 && m[2]==0 && m[3]==0 && m[4]==2 && m[5]==0);
  cmd((uint8_t[]){0x0B},1); assert(jump);
  cmd((uint8_t[]){0x0C},1); assert(m[1]==0);
  // a data window that mirrors code flash is never written
  memcpy(data_flash+0x400, code_flash+0x400, 16); erases=0;
  dynamic_keymap_init(); dynamic_keymap_set_keycode(0,0,0,KC_Z); now_ms=20000; dynamic_keymap_task(); assert(erases==0);
  printf("all VIA host tests passed\n");
}
