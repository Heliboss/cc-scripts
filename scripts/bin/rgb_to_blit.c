#include <stdio.h>
#include <stdint.h>
#include <string.h>
#define BYTE2(a, b) (((uint32_t)(a) << 8) | (uint32_t)(b))
#define COLOR(r, g, b) (((uint32_t)(r) << 16) | ((uint32_t)(g) << 8) | (uint32_t)(b))
int main(void) {
  static unsigned char lut[1 << 24] = {0};
  FILE *p = fopen("output/video.bv2", "rb");
  fgetc(p);
  fgetc(p);
  fgetc(p);
  unsigned int w = fgetc(p);
  unsigned int width = BYTE2(w, fgetc(p));
  unsigned int h = fgetc(p);
  unsigned int height = BYTE2(h, fgetc(p));
  unsigned int framesize = width * height;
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
  unsigned int e = 1;
  unsigned int f = 0;
  unsigned int previous[framesize];
  unsigned int current[framesize];
  while ((r = fgetc(v)) != EOF) {
    g = fgetc(v);
    b = fgetc(v);
    if (d == 256) {
      d = lut[COLOR(r, g, b)];
    } else {
      current[f] = (d << 4) | lut[COLOR(r, g, b)];
      d = 256;
      if (++f == framesize) {
        for (unsigned int j = 0; j < framesize; j++) {
          if (e) {
            fputc(current[j], o);
          } else {
            fputc((unsigned char)(current[j] - previous[j]), o);
          }
        }
        e = 0;
        f = 0;
        memcpy(previous, current, sizeof(current));
      }
    }
  }
  fclose(v);
  fclose(o);
  return 0;
}
