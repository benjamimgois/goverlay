prefix = /usr/local
bindir = /bin
libexecdir = /libexec
datadir = /share
LAZARUS_DIR ?= $(shell for d in /usr/lib/lazarus /usr/share/lazarus /usr/local/lib/lazarus; do if [ -d "$$d/lcl" ]; then echo "$$d"; break; fi; done)
LAZBUILDOPTS ?= --ws=qt6 $(if $(LAZARUS_DIR),--lazarusdir=$(LAZARUS_DIR))

all: goverlay start_goverlay.sh bgmod bgmod-uninstaller pascube bgmod-splash

goverlay: *.pas *.lfm goverlay.lpi goverlay.lpr goverlay.ico
	lazbuild goverlay.lpi --bm=Release $(LAZBUILDOPTS)

pascube: pascube_src/pascube.lpi pascube_src/pascube.lpr $(wildcard pascube_src/src/*.pas)
	lazbuild pascube_src/pascube.lpi $(LAZBUILDOPTS)
	cp --remove-destination pascube_src/pascube ./pascube

bgmod-splash: bgmod_splash_src/bgmod_splash.lpi bgmod_splash_src/bgmod_splash.lpr bgmod_splash_src/splash_form.pas tzguard.pas
	lazbuild bgmod_splash_src/bgmod_splash.lpi $(LAZBUILDOPTS)
	cp bgmod_splash_src/bgmod-splash ./bgmod-splash
	mkdir -p data/bgmod
	cp bgmod-splash data/bgmod/bgmod-splash

bgmod: bgmod.lpr tzguard.pas pe_utils.pas bgmod.conf
	mkdir -p obj_bgmod
	fpc -O3 -gl -FUobj_bgmod bgmod.lpr
	mkdir -p data/bgmod
	cp bgmod data/bgmod/bgmod
	cp bgmod.conf data/bgmod/bgmod.conf

bgmod-uninstaller: bgmod-uninstaller.lpr tzguard.pas pe_utils.pas
	mkdir -p obj_bgmod_uninst
	fpc -O3 -gl -FUobj_bgmod_uninst bgmod-uninstaller.lpr
	mkdir -p data/bgmod
	cp bgmod-uninstaller data/bgmod/bgmod-uninstaller

data/goverlay.sh: data/goverlay.sh.in
	sed s%@libexecdir@%$(prefix)$(libexecdir)%g data/goverlay.sh.in > data/goverlay.sh

start_goverlay.sh: data/goverlay.sh.in
	sed s%@libexecdir@%.%g data/goverlay.sh.in > start_goverlay.sh
	chmod +x start_goverlay.sh

clean:
	rm -f goverlay goverlay.dbg goverlay.res goverlay.lps goverlay_*.tar.xz
	rm -f pascube pascube_src/pascube pascube_src/pascube.res pascube_src/pascube.lps
	rm -rf pascube_src/lib/ pascube_src/backup/
	rm -f bgmod-splash bgmod_splash_src/bgmod-splash bgmod_splash_src/bgmod_splash.res bgmod_splash_src/bgmod_splash.lps
	rm -rf bgmod_splash_src/lib/ bgmod_splash_src/backup/
	rm -f bgmod bgmod-uninstaller bgmod.o bgmod-uninstaller.o
	rm -rf obj_bgmod/ obj_bgmod_uninst/
	rm -f data/bgmod/bgmod data/bgmod/bgmod-uninstaller data/bgmod/bgmod-splash data/bgmod/bgmod.conf
	rm -f start_goverlay.sh data/goverlay.sh
	rm -rf lib/ backup/
	rm -f *.o *.ppu *.or *.compiled *.dbg *.res
	rm -f tests/logic/logic_tests tests/gui/gui_tests tests/gui/gui_tests.compiled
	rm -rf tests/logic/lib/ tests/gui/lib/ tests/logic/backup/ tests/gui/backup/

install: goverlay pascube bgmod bgmod-uninstaller bgmod-splash data/goverlay.sh
	install -D -m=755 goverlay $(DESTDIR)$(prefix)$(libexecdir)/goverlay
	install -D -m=755 pascube $(DESTDIR)$(prefix)$(libexecdir)/pascube
	install -D -m=755 bgmod $(DESTDIR)$(prefix)$(libexecdir)/bgmod
	install -D -m=755 bgmod-uninstaller $(DESTDIR)$(prefix)$(libexecdir)/bgmod-uninstaller
	install -D -m=755 bgmod-splash $(DESTDIR)$(prefix)$(libexecdir)/bgmod-splash
	install -D -m=755 data/goverlay.sh $(DESTDIR)$(prefix)$(bindir)/goverlay
	install -D -m=644 data/io.github.benjamimgois.goverlay.desktop $(DESTDIR)$(prefix)$(datadir)/applications/io.github.benjamimgois.goverlay.desktop
	install -D -m=644 data/io.github.benjamimgois.goverlay.metainfo.xml $(DESTDIR)$(prefix)$(datadir)/metainfo/io.github.benjamimgois.goverlay.metainfo.xml
	install -D -m=644 data/goverlay.1 $(DESTDIR)$(prefix)$(datadir)/man/man1/goverlay.1
	install -D -m=644 data/icons/128x128/goverlay.png $(DESTDIR)$(prefix)$(datadir)/icons/hicolor/128x128/apps/io.github.benjamimgois.goverlay.png
	install -D -m=644 data/icons/256x256/goverlay.png $(DESTDIR)$(prefix)$(datadir)/icons/hicolor/256x256/apps/io.github.benjamimgois.goverlay.png
	install -D -m=644 data/icons/512x512/goverlay.png $(DESTDIR)$(prefix)$(datadir)/icons/hicolor/512x512/apps/io.github.benjamimgois.goverlay.png
	install -D -m=644 data/icons/goverlay.svg $(DESTDIR)$(prefix)$(datadir)/icons/hicolor/scalable/apps/io.github.benjamimgois.goverlay.svg
	install -d $(DESTDIR)$(prefix)$(datadir)/goverlay/assets
	cp -r assets/* $(DESTDIR)$(prefix)$(datadir)/goverlay/assets/
	chmod +x $(DESTDIR)$(prefix)$(datadir)/goverlay/assets/goverlay-steam-shortcut.py
	chmod +x $(DESTDIR)$(prefix)$(datadir)/goverlay/assets/goverlay-steam-launch.sh
	install -d $(DESTDIR)$(prefix)$(datadir)/goverlay/data
	cp data/*.png $(DESTDIR)$(prefix)$(datadir)/goverlay/data/
	install -d $(DESTDIR)$(prefix)$(datadir)/goverlay/data/icons
	cp -r data/icons/* $(DESTDIR)$(prefix)$(datadir)/goverlay/data/icons/
	install -d $(DESTDIR)$(prefix)$(datadir)/goverlay/data/steam_grid
	cp -r data/steam_grid/* $(DESTDIR)$(prefix)$(datadir)/goverlay/data/steam_grid/
	install -d $(DESTDIR)$(prefix)$(datadir)/goverlay/data/mangohud-next
	cp -r data/mangohud-next/* $(DESTDIR)$(prefix)$(datadir)/goverlay/data/mangohud-next/
	install -d $(DESTDIR)$(prefix)$(datadir)/goverlay/languages
	cp -r languages/* $(DESTDIR)$(prefix)$(datadir)/goverlay/languages/
	install -d $(DESTDIR)$(prefix)$(datadir)/goverlay/bgmod
	cp -r data/bgmod/* $(DESTDIR)$(prefix)$(datadir)/goverlay/bgmod/
	rm -f $(DESTDIR)$(prefix)$(datadir)/goverlay/bgmod/bgmod
	rm -f $(DESTDIR)$(prefix)$(datadir)/goverlay/bgmod/bgmod-uninstaller
	rm -f $(DESTDIR)$(prefix)$(datadir)/goverlay/bgmod/bgmod-splash

uninstall:
	rm -f $(DESTDIR)$(prefix)$(libexecdir)/goverlay
	rm -f $(DESTDIR)$(prefix)$(libexecdir)/pascube
	rm -f $(DESTDIR)$(prefix)$(libexecdir)/bgmod
	rm -f $(DESTDIR)$(prefix)$(libexecdir)/bgmod-uninstaller
	rm -f $(DESTDIR)$(prefix)$(libexecdir)/bgmod-splash
	rm -f $(DESTDIR)$(prefix)$(bindir)/goverlay
	rm -f $(DESTDIR)$(prefix)$(datadir)/applications/io.github.benjamimgois.goverlay.desktop
	rm -f $(DESTDIR)$(prefix)$(datadir)/metainfo/io.github.benjamimgois.goverlay.metainfo.xml
	rm -f $(DESTDIR)$(prefix)$(datadir)/man/man1/goverlay.1
	rm -f $(DESTDIR)$(prefix)$(datadir)/icons/hicolor/128x128/apps/io.github.benjamimgois.goverlay.png
	rm -f $(DESTDIR)$(prefix)$(datadir)/icons/hicolor/256x256/apps/io.github.benjamimgois.goverlay.png
	rm -f $(DESTDIR)$(prefix)$(datadir)/icons/hicolor/512x512/apps/io.github.benjamimgois.goverlay.png
	rm -f $(DESTDIR)$(prefix)$(datadir)/icons/hicolor/scalable/apps/io.github.benjamimgois.goverlay.svg
	rm -rf $(DESTDIR)$(prefix)$(datadir)/goverlay

tests:
	appstreamcli validate --pedantic data/io.github.benjamimgois.goverlay.metainfo.xml
	desktop-file-validate data/io.github.benjamimgois.goverlay.desktop

test: test-tzguard test-logic test-gui

test-tzguard:
	sh tests/tzguard/run.sh

test-logic: bgmod bgmod-uninstaller bgmod-splash
	lazbuild tests/logic/logic_tests.lpi $(LAZBUILDOPTS)
	./tests/logic/logic_tests

test-gui:
	lazbuild tests/gui/gui_tests.lpi $(LAZBUILDOPTS)
	./tests/gui/gui_tests

tarball: goverlay start_goverlay.sh
	tar -cJf goverlay_${VERSION}.tar.xz goverlay start_goverlay.sh

.PHONY: all data/goverlay.sh start_goverlay.sh clean install uninstall tests test test-tzguard test-logic test-gui tarball
