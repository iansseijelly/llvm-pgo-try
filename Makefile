cc = clang
PROG = sort
SRC = $(PROG).c
OPT_FLAG = -O2

$(PROG): $(SRC)
	$(cc) $(OPT_FLAG) -o $(PROG) $(SRC)

$(PROG)-instrumented: $(SRC)
	$(cc) $(OPT_FLAG) -o $(PROG)-instrumented $(SRC) -fprofile-instr-generate

merge:
	llvm-profdata merge -output=code.profdata default.profraw

$(PROG)-pgo: $(SRC) code.profdata
	$(cc) $(OPT_FLAG) -o $(PROG)-pgo $(SRC) -fprofile-instr-use=code.profdata

show:
	llvm-profdata show --all-functions --counts code.profdata

dump-%:
	llvm-objdump -d $* > $*.dump

clean:
	rm -f $(PROG) $(PROG)-instrumented $(PROG)-pgo default.profraw code.* *.dump