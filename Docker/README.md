# Projekt kompilieren

## Option A - Lokal kompilieren

Um das Projekt lokal zu kompilieren brauchen wir zuerst:

- `fpc` (free pascal compiler)
- `lazarus` (IDE)

Keine Angst, man muss nicht in Lazarus entwickeln, obwohl das keine schlecht Wahl ist. Allerdings brauchen wir einge Komponenten von Larazus um das Projekt zu bauen. Spezifischer aus der LCL(Lazarus Component Library).

Und der Compiler muss noch darauf ausgelegt werden überhaupt ins Zielsystem zu kompilieren. Unser Zielsystem ist:

- OS: `Win32`
- CPU: `i386`

Ja darauf muss man bei Pascal achten. Wieso ist das unser Zielsystem? Noch wollen wir nichts am Projekt ändern, also tragen wir die Last der Vergangenheit.

fpc kann nicht von natur aus cross-compilen. Das wäre ja zu einfach. Unzwar müssen wir dafür fpc selber kompilieren (deswegen dauert es ein wenig das Docker Image zu bauen). Wie das funktioniert steht in folgendem [Guide](https://lazplanet.blogspot.com/2020/05/cross-compile-on-lazarus.html) (Windows/Linux).

Danach entweder in Lazarus das Zielsystem unter Projekteinstellungen setzen und fröhlich kompilieren oder mittels lazbuild:

```shell
lazbuild --build-all --os=win32 --cpu=i386 --ws=win32 space.lpi
```

## Option B - Docker Container

Wer keine Lust hat, das ganze Pascal-Zeug lokal zu installieren, kann einfach Docker Compose nutzen. Wir haben das Setup in vier Services aufgeteilt: einen zum Kompilieren, einen zum direkten Ausführen, einen zum Testen und einen zum Messen der Testabdeckung.

Die Images enthalten nur die Werkzeuge (alles in `Docker/Dockerfile`), der Code wird beim Start eingebunden. Nach einer Codeänderung muss also nichts neu gebaut werden, sondern nur der Befehl erneut ausgeführt werden.

### Kompilieren

Beim ersten Ausführen wird das Docker-Image gebaut (keine Sorge, das dauert nur einmalig ein paar Minuten). Anschließend wird das Projekt automatisch kompiliert:

```shell
    docker compose run --rm compiler
```

Danach sollten die space.exe und weitere lustige Dateien im Verzeichnis auftauchen.

### Ausführen (Nur Linux/MacOS)

Um die kompilierte grafische Anwendung direkt im Container zu testen, leiten wir das Display an den X11-Server des Hosts weiter. Der Runner kann wie folgt gestartet werden:

```shell
    docker compose run --rm runner
```

#### Linux

Der Container nutzt die $DISPLAY-Umgebungsvariable. Gegebenenfalls musst du vorher lokale Verbindungen zum X-Server mit xhost +local: erlauben, damit sich das Fenster öffnen darf.

#### MacOS

Auf MacOS ist die X11-Unterstützung nicht mehr standardmäßig vorhanden. Du musst vorher XQuartz installieren und starten.
Hier ist eine Anleitung dazu: https://gist.github.com/roaldnefs/fe9f36b0e8cf2890af14572c083b516c

 Danach kannst du in den Einstellungen von XQuartz unter "Security" die Option "Allow connections from network clients" aktivieren und "Authenticate connections" deaktivieren. Anschließend musst du in deinem Terminal die DISPLAY-Variable setzen:

```shell
export DISPLAY=:0
```

Nach dem export Schritt, den localhost zu X11 hinzufügen mit
```shell
xhost + 127.0.0.1
```


Sollte xhost + 127.0.0.1 nicht sagen: 127.0.0.1 being added to access control list
```shell
/opt/X11/bin/xhost + 127.0.0.1
```
benutzen.


Zuletzt DISPLAY auf host.docker.internal:0 setzen und XQuartz neu starten:
```shell
export DISPLAY=host.docker.internal:0
```

Diese vier Schritte müssen nach einem Neustart des Terminals eventuell wiederholt werden.

### Testen

Die automatischen Tests können wie folgt ausgeführt werden:

```shell
    docker compose run --rm tester
```

Die Tests werden für `Win32`/`i386` kompiliert und im Container unter Wine ausgeführt. Kompiliert wird nach `/tmp` im Container.

### Test-Coverage

Die Testabdeckung misst der `coverage`-Service:

```shell
    docker compose run --rm coverage
```

Das Ergebnis landet in `coverage.xml` (Coverage-Format von SonarQube) und wird im `Analyze`-Workflow an SonarQube übergeben.

Gemessen wird mit [kcov](https://github.com/SimonKagstrom/kcov). Das kann nur Linux-Programme messen, deshalb werden die Tests hier für Linux (GTK2) gebaut. Die normalen Tests laufen weiter als `Win32`-Programm unter Wine.

Ein paar Dinge, die man wissen sollte:

- Neue Units müssen in `tests/TestRunner.lpr` unter `uses` eingetragen werden. Dann zählen sie auch ohne Tests mit, nämlich als nicht abgedeckt.
- Code, der nur unter Windows kompiliert, gehört in `{$IFDEF MSWINDOWS}`. Er wird nicht gemessen.
- Es wird nur Zeilenabdeckung gemessen, keine Verzweigungen.

### Dateirechte (Linux)

Der `compiler` schreibt die `.exe`-Dateien ins Repo und läuft deshalb mit der UID/GID aus `APP_UID`/`APP_GID` (Standard: `1000`). Im Dev Container und in der CI werden die Variablen automatisch gesetzt. Wer außerhalb davon mit einer anderen UID arbeitet, exportiert sie vorher:

```shell
export APP_UID=$(id -u) APP_GID=$(id -g)
```

Bricht das Kompilieren mit `Unable to write` bzw. `Permission denied` ab, stammen die Build-Dateien noch aus einem Lauf mit einer anderen UID. Dann die alten Build-Dateien (`*.exe`, `*.o`, `*.ppu`, `*.res`, `lib/`) einmal löschen.
