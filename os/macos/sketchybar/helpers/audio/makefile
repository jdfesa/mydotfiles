bin/audio: audio.c | bin
	clang -std=c99 -O2 -fblocks -framework CoreAudio -framework AudioToolbox -framework CoreFoundation $< -o $@

bin:
	mkdir bin
