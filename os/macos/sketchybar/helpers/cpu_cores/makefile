bin/cpu_cores: cpu_cores.c | bin
	clang -std=c99 -O2 -Wno-four-char-constants -framework IOKit $< -o $@

bin:
	mkdir bin
