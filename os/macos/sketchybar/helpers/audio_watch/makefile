bin/audio_watch: audio_watch.c | bin
	clang -std=c99 -O2 -fblocks -framework CoreAudio -framework AudioToolbox -framework CoreFoundation $< -o $@

bin:
	mkdir bin
