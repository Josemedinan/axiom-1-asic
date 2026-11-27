.PHONY: test check clean
test:
	mkdir -p build
	iverilog -g2012 -s tb -o build/test rtl/axiom_shared16.sv tests/tb.sv
	vvp build/test
check:
	ruby scripts/check.rb
clean:
	rm -rf build
