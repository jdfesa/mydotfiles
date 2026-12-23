// Draws a popup panel. Reads one shape or text per line from stdin and writes
// the picture to the PNG given as argument:
//   size W H
//   rect X Y W H COLOR RADIUS LINE            LINE 0 fills it
//   erase X Y W H
//   text X Y ALIGN SIZE STYLE COLOR STRING    ALIGN l, c or r; Y is the top
//   squares X Y COLOR...
//   dots X Y DIRECTION ROWS COLOR... STEP...  one color per row, one step per column
//   curve X Y W H COLOR VALUE...              VALUE from 0 to 1, with a fill below
// Lengths are points from the top left corner and colors 0xAARRGGBB.
// shortcut: one pixel per point; on a Retina display draw it at 2x and show it
// with image.scale = 0.5.
#include <CoreText/CoreText.h>
#include <ImageIO/ImageIO.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define FAMILY "MesloLGM Nerd Font"
#define MAX_VALUES 1024

static CGContextRef canvas;

static void set_color(unsigned color, double opacity) {
  double r = (color >> 16 & 0xff) / 255.0, g = (color >> 8 & 0xff) / 255.0, b = (color & 0xff) / 255.0;
  double a = (color >> 24) / 255.0;
  CGContextSetRGBFillColor(canvas, r, g, b, a * opacity);
  CGContextSetRGBStrokeColor(canvas, r, g, b, a);
}

static CTFontRef font_for(double size, const char *style) {
  static struct { double size; char style[16]; CTFontRef font; } cache[16];
  int i = 0;
  while (i < 15 && cache[i].font && (cache[i].size != size || strcmp(cache[i].style, style))) i++;
  if (!cache[i].font || cache[i].size != size || strcmp(cache[i].style, style)) {
    CFStringRef name = CFStringCreateWithCString(NULL, style, kCFStringEncodingUTF8);
    const void *keys[] = {kCTFontFamilyNameAttribute, kCTFontStyleNameAttribute};
    const void *values[] = {CFSTR(FAMILY), name};
    CFDictionaryRef attributes = CFDictionaryCreate(NULL, keys, values, 2, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    cache[i].font = CTFontCreateWithFontDescriptor(CTFontDescriptorCreateWithAttributes(attributes), size, NULL);
    cache[i].size = size;
    snprintf(cache[i].style, sizeof cache[i].style, "%s", style);
  }
  return cache[i].font;
}

static void draw_text(double x, double y, char align, double size, const char *style, unsigned color, const char *string) {
  CFStringRef text = CFStringCreateWithCString(NULL, string, kCFStringEncodingUTF8);
  if (!text) return;
  CTFontRef font = font_for(size, style);
  // Whole pixels per character: sharper on a 1x display, and columns line up.
  UniChar zero = '0';
  CGGlyph glyph;
  CTFontGetGlyphsForCharacters(font, &zero, &glyph, 1);
  double advance = CTFontGetAdvancesForGlyphs(font, kCTFontOrientationDefault, &glyph, NULL, 1);
  double kern = round(advance) - advance;
  CFNumberRef spacing = CFNumberCreate(NULL, kCFNumberDoubleType, &kern);
  const void *keys[] = {kCTFontAttributeName, kCTForegroundColorFromContextAttributeName, kCTKernAttributeName};
  const void *values[] = {font, kCFBooleanTrue, spacing};
  CFDictionaryRef attributes = CFDictionaryCreate(NULL, keys, values, 3, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
  CTLineRef line = CTLineCreateWithAttributedString(CFAttributedStringCreate(NULL, text, attributes));
  double width = CTLineGetTypographicBounds(line, NULL, NULL, NULL);
  // An icon can be wider than its character: center what shows of it.
  if (align == 'c' && (*string & 0x80)) x -= CGRectGetMidX(CTLineGetBoundsWithOptions(line, kCTLineBoundsUseGlyphPathBounds));
  else if (align != 'l') x -= align == 'c' ? width / 2 : width;
  set_color(color, 1);
  CGContextSetTextPosition(canvas, round(x), y + round(CTFontGetAscent(font)));
  CTLineDraw(line, canvas);
}

static void draw_rect(double x, double y, double w, double h, unsigned color, double radius, double line) {
  CGRect rect = CGRectInset(CGRectMake(x, y, w, h), line / 2, line / 2);
  radius = fmin(radius, fmin(rect.size.width, rect.size.height) / 2);
  CGPathRef path = CGPathCreateWithRoundedRect(rect, radius, radius, NULL);
  set_color(color, 1);
  CGContextSetLineWidth(canvas, line);
  CGContextAddPath(canvas, path);
  CGContextDrawPath(canvas, line > 0 ? kCGPathStroke : kCGPathFill);
  CGPathRelease(path);
}

// A usage bar: one square per character, in the middle of a line of text.
static void draw_squares(double x, double y, char *rest) {
  char *end;
  for (unsigned color = (unsigned)strtoul(rest, &end, 16); end != rest; rest = end, color = (unsigned)strtoul(rest, &end, 16), x += 7) {
    set_color(color, 1);
    CGContextFillRect(canvas, CGRectMake(x, y + 6, 6, 6));
  }
}

// Columns of dots as in btop's braille graphs: 4 points apart, 4 dots per row.
static void draw_dots(double x, double y, int down, int rows, char *rest) {
  unsigned colors[16] = {0};
  for (int i = 0; i < rows && i < 16; i++) colors[i] = (unsigned)strtoul(rest, &rest, 16);
  char *end;
  for (long step = strtol(rest, &end, 10); end != rest; rest = end, step = strtol(rest, &end, 10), x += 4)
    for (int dot = 0; dot < step && dot < 4 * rows; dot++) {
      set_color(colors[dot / 4], 1);
      CGContextFillRect(canvas, CGRectMake(x, down ? y + 3 * dot : y + 12 * rows - 3 * dot - 2, 2, 2));
    }
}

static void draw_curve(double x, double y, double w, double h, unsigned color, char *rest) {
  double v[MAX_VALUES];
  int n = 0;
  char *end;
  for (double value = strtod(rest, &end); end != rest && n < MAX_VALUES; rest = end, value = strtod(rest, &end)) v[n++] = value;
  if (n < 2) return;
  double step = w / (n - 1);
  CGMutablePathRef path = CGPathCreateMutable();
#define Y(i) (y + h * (1 - v[(i) < 0 ? 0 : (i) >= n ? n - 1 : (i)]))
  CGPathMoveToPoint(path, NULL, x, Y(0));
  // Catmull-Rom through the values, as Bézier segments.
  for (int i = 0; i < n - 1; i++)
    CGPathAddCurveToPoint(path, NULL, x + (i + 1.0 / 3) * step, Y(i) + (Y(i + 1) - Y(i - 1)) / 6,
                          x + (i + 2.0 / 3) * step, Y(i + 1) - (Y(i + 2) - Y(i)) / 6, x + (i + 1) * step, Y(i + 1));
  CGMutablePathRef area = CGPathCreateMutableCopy(path);
  CGPathAddLineToPoint(area, NULL, x + w, y + h);
  CGPathAddLineToPoint(area, NULL, x, y + h);
  CGPathCloseSubpath(area);
  set_color(color, 0.3);
  CGContextAddPath(canvas, area);
  CGContextFillPath(canvas);
  CGContextSetLineWidth(canvas, 2);
  CGContextAddPath(canvas, path);
  CGContextStrokePath(canvas);
}

int main(int argc, char **argv) {
  if (argc != 2) return fprintf(stderr, "usage: panel_image <file.png> < shapes\n"), 2;
  char *line = NULL;
  size_t capacity = 0;
  ssize_t length;
  while ((length = getline(&line, &capacity, stdin)) > 0) {
    if (line[length - 1] == '\n') line[length - 1] = 0;
    double x, y, w, h, radius, width;
    unsigned color;
    char align, style[16];
    int rest = 0, rows;
    if (sscanf(line, "size %lf %lf", &w, &h) == 2 && !canvas && w >= 1 && h >= 1 && w <= 4096 && h <= 4096) {
      CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
      canvas = CGBitmapContextCreate(NULL, (size_t)w, (size_t)h, 8, 0, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
      CGContextTranslateCTM(canvas, 0, (size_t)h);
      CGContextScaleCTM(canvas, 1, -1);
      CGContextSetTextMatrix(canvas, CGAffineTransformMakeScale(1, -1));
    } else if (!canvas) {
      return fprintf(stderr, "the first line must be the size\n"), 2;
    } else if (sscanf(line, "rect %lf %lf %lf %lf %x %lf %lf", &x, &y, &w, &h, &color, &radius, &width) == 7) {
      draw_rect(x, y, w, h, color, radius, width);
    } else if (sscanf(line, "erase %lf %lf %lf %lf", &x, &y, &w, &h) == 4) {
      CGContextClearRect(canvas, CGRectMake(x, y, w, h));
    } else if (sscanf(line, "text %lf %lf %c %lf %15s %x%n", &x, &y, &align, &w, style, &color, &rest) == 6 && rest) {
      if (line[rest]) draw_text(x, y, align, w, style, color, line + rest + 1);
    } else if (sscanf(line, "squares %lf %lf%n", &x, &y, &rest) == 2 && rest) {
      draw_squares(x, y, line + rest);
    } else if (sscanf(line, "dots %lf %lf %c %d%n", &x, &y, &align, &rows, &rest) == 4 && rest) {
      draw_dots(x, y, align == 'd', rows, line + rest);
    } else if (sscanf(line, "curve %lf %lf %lf %lf %x%n", &x, &y, &w, &h, &color, &rest) == 5 && rest) {
      draw_curve(x, y, w, h, color, line + rest);
    } else {
      fprintf(stderr, "unknown line: %s\n", line);
    }
  }
  if (!canvas) return fprintf(stderr, "nothing to draw\n"), 2;

  // SketchyBar never sees a half written file.
  char partial[1024];
  snprintf(partial, sizeof partial, "%s.%d", argv[1], getpid());
  CFURLRef url = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8 *)partial, (CFIndex)strlen(partial), false);
  CGImageDestinationRef file = CGImageDestinationCreateWithURL(url, CFSTR("public.png"), 1, NULL);
  if (!file) return perror(argv[1]), 1;
  CGImageDestinationAddImage(file, CGBitmapContextCreateImage(canvas), NULL);
  if (!CGImageDestinationFinalize(file) || rename(partial, argv[1])) return perror(argv[1]), unlink(partial), 1;
  return 0;
}
