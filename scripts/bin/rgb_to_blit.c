#include <stdio.h>
#include <stdint.h>
#define COLOR(a, b, c) (((uint32_t)(a) << 16) | ((uint32_t)(b) << 8) | (uint32_t)(c))
int main(void) {
  static unsigned char lut[1 << 24] = {0};
  FILE *p = fopen("output/palette.color", "r");
  char line[8];
  int j = 0;
  fgets(line, sizeof(line), p);
  fgets(line, sizeof(line), p);
  while (fgets(line, sizeof(line), p) != NULL) {
    unsigned int r, g, b;
    sscanf(line, "%2x%2x%2x", &r, &g, &b);
    lut[COLOR(r, g, b)] = (unsigned char) j++;
  }
  fclose(p);
  FILE *v = fopen("temp/video.rgb", "rb");
  FILE *o = fopen("output/video.blit", "wb");
  int a, b, c;
  int d = -1;
  int i = 0;
  while ((a = fgetc(v)) != EOF) {
    b = fgetc(v);
    c = fgetc(v);
    if (d == -1) {
      d = lut[COLOR(a, b, c)];
    } else {
      fputc((d << 4) | lut[COLOR(a, b, c)], o);
      d = -1;
    }
  }
  fclose(v);
  fclose(o);
  return 0;
}
