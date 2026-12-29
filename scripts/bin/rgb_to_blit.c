#include <stdio.h>
#include <stdint.h>
#include <string.h>

#define BYTE2(a, b) (((uint32_t)(a) << 8) | (uint32_t)(b))
#define COLOR(r, g, b) (((uint32_t)(r) << 16) | ((uint32_t)(g) << 8) | (uint32_t)(b))

void putRun(unsigned int run, unsigned int skip, FILE *o) {
  unsigned int base = skip ? 127 : 255;
  if (run < 127) {
    if (skip) {
      fputc(run, o);
    } else {
      fputc(run + 128, o);
    }
  } else {
    fputc(base, o);
    run -= 126;
    while (run >= 255) {
      fputc(255, o);
      run -= 255;
    }
    fputc(run, o);
  }
}

void calculateRun(unsigned int e, unsigned int f, unsigned int framesize, unsigned int run[framesize], FILE *o) {
  if (e > f) {
    putRun(e, 1, o);
    for (unsigned int i = 0; i < e; i++) {
      fputc(run[i], o);
    }
  } else {
    putRun(f, 0, o);
    fputc(run[0], o);
  }
}

void rle(unsigned int framesize, unsigned int frame[framesize], FILE *o) {
  unsigned int d = 0;
  unsigned int f = 0;
  unsigned int e = 0;
  unsigned int previous, current, run[framesize];
  for (unsigned int i = 0; i < framesize; i++) {
    current = frame[i];
    if (d) {
      if (previous == current) {
        if (e > 0) {
          calculateRun(e, f, framesize, run, o);
        }
        f++;
        e = 0;
      } else {
        if (f == 0) {
          run[e++] = previous;
        } else {
          run[0] = previous;
          calculateRun(e, f + 1, framesize, run, o);
        }
        f = 0;
      }
    }
    previous = current;
    d = 1;
  }
  if (e > 0) {
    run[e] = current;
    calculateRun(e + 1, f, framesize, run, o);
  } else {
    run[0] = current;
    calculateRun(e, f + 1, framesize, run, o);
  }
}

int main(void) {
  static unsigned char lut[1 << 24];
  FILE *p = fopen("output/video.bv2", "rb");
  fgetc(p);
  fgetc(p);
  fgetc(p);
  unsigned int w = fgetc(p);
  unsigned int width = BYTE2(w, fgetc(p));
  unsigned int h = fgetc(p);
  unsigned int height = BYTE2(h, fgetc(p));
  unsigned int framesize = width * height / 2;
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
  unsigned int delta[framesize];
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
            delta[j] = current[j];
          } else {
            delta[j] = (unsigned char)(current[j] - previous[j]);
          }
        }
        rle(framesize, delta, o);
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
