.PHONY: test demo grafico clean

test:
	sh tests/testes.sh

demo:
	./bin/ara360 demo

grafico:
	./bin/ara360 grafico > assets/grafico.svg

clean:
	rm -f *.db
