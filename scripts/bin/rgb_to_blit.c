#include <stdio.h>
#include <stdint.h>
#define COLOR(r, g, b) (((uint32_t)(r) << 16) | ((uint32_t)(g) << 8) | (uint32_t)(b))
int main(void) {
  static unsigned char lut[1 << 24] = {0};
  FILE *p = fopen("output/video.bv2", "rb");
  fgetc(p);
  fgetc(p);
  fgetc(p);
  fgetc(p);
  fgetc(p);
  fgetc(p);
  fgetc(p);
  fgetc(p);
  for (unsigned int i = 0; i < 16; i++) {
    unsigned int r, g, b;
    r = fgetc(p);
    g = fgetc(p);
    b = fgetc(p);
    lut[COLOR(r, g, b)] = (unsigned char) i;
  }
  fclose(p);
  FILE *v = fopen("temp/video.rgb", "rb");
  FILE *o = fopen("output/video.bv2", "ab");
  unsigned int r, g, b;
  unsigned int d = 256;
  while ((r = fgetc(v)) != EOF) {
    g = fgetc(v);
    b = fgetc(v);
    if (d == 256) {
      d = lut[COLOR(r, g, b)];
    } else {
      fputc((d << 4) | lut[COLOR(r, g, b)], o);
      d = 256;
    }
  }
  fclose(v);
  fclose(o);
  return 0;
}
