.PHONY: all clean run

all: holycmatrix

holycmatrix: holycmatrix.HC lib/libtos.a lib/libnchelper.so
	hcc holycmatrix.HC -o holycmatrix -clibs="-L./lib -lncurses -lnchelper"

lib/libtos.a:
	@echo "libtos.a missing. Build holyc-lang first:"
	@echo "  git clone https://github.com/Jamesbarford/holyc-lang"
	@echo "  cd holyc-lang && cmake -B build -S src && cmake --build build"
	@echo "  cd src/holyc-lib && ../../hcc -lib tos all.HC"
	@echo "  cp tos.a /path/to/holycmatrix/lib/libtos.a"
	@exit 1

lib/libnchelper.so: nchelper.c
	gcc -shared -fPIC -o lib/libnchelper.so nchelper.c -lncurses

clean:
	rm -f holycmatrix

run: holycmatrix
	LD_LIBRARY_PATH=./lib ./holycmatrix
