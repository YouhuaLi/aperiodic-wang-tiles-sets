culik_kari.pdf: culik_kari.tex fig_omega.tex culik_kari_tiles.sage
	pdflatex culik_kari
	sage culik_kari.sagetex.sage
	pdflatex culik_kari
	pdflatex culik_kari

fig_omega.tex: make_figure.sage culik_kari_tiles.sage
	sage make_figure.sage

clean:
	rm -f *.aux *.log *.out *.sagetex.* *.sage.py sage-plots-for-* -r
