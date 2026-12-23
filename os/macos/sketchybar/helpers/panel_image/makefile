bin/panel_image: panel_image.c | bin
	clang -std=c99 -O2 -framework CoreFoundation -framework CoreGraphics -framework CoreText -framework ImageIO $< -o $@

bin:
	mkdir bin
