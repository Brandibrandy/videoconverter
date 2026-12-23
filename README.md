# Video Converter

A browser-based video converter built with Java 11, JSP/Servlets, Apache Tomcat 9, and FFmpeg. Upload a video, choose an output format, start a conversion, and download the result from the same browser session. The application does not require an account or a database.

## What the web app does

- Accepts a video through the upload area (click to browse or drag and drop).
- Checks supported input formats, previews the selected video locally when browser playback is available, and displays its name, size, and format.
- Shows byte-based upload progress while the selected video is being sent to the server.
- Converts the uploaded video to a format selected in the web interface.
- Shows live conversion progress based on the media time processed and provides a download when conversion finishes.
- Provides a preview of the converted file and lets you start another conversion or clear the current session.
- Provides About, FAQ, Contact, Privacy, and Terms pages.
- Uses a responsive, keyboard-accessible layout, with readable status messages, dismissible success/error notifications, and helpful error pages.
- Includes a compact mobile navigation menu and a format picker styled consistently across browsers.

### Formats and limits

The server accepts MP4, MOV, AVI, MKV, WEBM, FLV, 3GP, MPG/MPEG, and M4V input files. The web interface offers MP4, MOV, AVI, MKV, WEBM, GIF, FLV, 3GP, and MPG output choices. GIF is an output-only format.

Uploads are limited to 2 GB by the server, with no 25 MB file-size cutoff. Conversion uses FFmpeg settings tuned for quick processing and small output files, including reduced resolution and frame rate. Conversions are not stopped by a fixed 25-second timeout.

Files are stored temporarily in a per-session directory under the Java temporary directory. The Clear/Convert another video action removes that session's files. The application also has a cleanup routine for files older than one hour, which runs during upload activity; this is not a scheduled background deletion service.

## Technology

- Java 11 source compatibility
- Java Servlet 4.0 and JSP
- Apache Maven (WAR packaging)
- Apache Tomcat 9
- FFmpeg and ffprobe
- Docker (optional)

## Run locally on Windows

### Requirements

- JDK 11 or later
- Maven 3.6 or later available on `PATH`
- Apache Tomcat 9
- FFmpeg installed, with both `ffmpeg.exe` and `ffprobe.exe` available on `PATH`

If you have not already checked out the source, clone it with:

```bat
git clone https://github.com/Brandibrandy/videoconverter.git C:\video-converter
```

### Build, deploy, and start Tomcat from Command Prompt

Update the Java and Tomcat directory values below to match your machine. The paths shown use the example JDK and Tomcat locations from the project setup. Paste this whole block into **Command Prompt (cmd.exe)** from any directory. It builds the WAR, deploys it as Tomcat's root application, and starts Tomcat on port 8080:

```bat
cd /d C:\video-converter
set "JAVA_HOME=C:\Program Files\Java\jdk-25.0.2"
set "CATALINA_HOME=C:\tools\apache-tomcat-9.0.125"
set "PATH=%JAVA_HOME%\bin;C:\ffmpeg\bin;%PATH%"
if not exist "%JAVA_HOME%\bin\java.exe" (echo JDK not found: %JAVA_HOME% & exit /b 1)
if not exist "%CATALINA_HOME%\bin\startup.bat" (echo Tomcat 9 not found: %CATALINA_HOME% & exit /b 1)
where ffmpeg >nul 2>nul
if errorlevel 1 (echo ffmpeg.exe was not found on PATH & exit /b 1)
where ffprobe >nul 2>nul
if errorlevel 1 (echo ffprobe.exe was not found on PATH & exit /b 1)
mvn clean package
if errorlevel 1 exit /b 1
if exist "%CATALINA_HOME%\webapps\ROOT" if not exist "%CATALINA_HOME%\webapps\ROOT-tomcat-default" ren "%CATALINA_HOME%\webapps\ROOT" ROOT-tomcat-default
copy /Y "target\video-converter.war" "%CATALINA_HOME%\webapps\ROOT.war"
if errorlevel 1 exit /b 1
call "%CATALINA_HOME%\bin\startup.bat"
```

When Tomcat has finished starting, open **http://localhost:8080/**. Keep the Tomcat window/process running while using the app. Stop Tomcat with:

```bat
call "%CATALINA_HOME%\bin\shutdown.bat"
```

For another build, stop Tomcat first, then rerun the build-and-deploy block. If you have a different application already deployed as Tomcat's ROOT, the block preserves its expanded directory as `ROOT-tomcat-default` on the first deployment; check that path before reusing or replacing it.

### Run with Docker in one command

With Docker Desktop running, open Command Prompt in the repository directory and run:

```bat
docker build -t video-converter . && docker run --rm -p 8080:8080 --name video-converter video-converter
```

Open **http://localhost:8080/**. Press `Ctrl+C` in the terminal to stop the container. The Docker image installs FFmpeg and runs the app in Tomcat, so a separate local JDK, Maven, Tomcat, and FFmpeg installation is not needed for this option.

## Publish to Docker Hub with GitHub Actions

The workflow at `.github/workflows/docker-publish.yml` builds the Docker image and pushes it to `bmmtechs/videoconverter` after every Git push. It publishes the branch name and full commit SHA as tags; Git tag pushes also publish that tag. The `latest` tag is updated only when the default branch is pushed.

Before the first run, create a Docker Hub access token with read and write permissions. In the GitHub repository, open **Settings → Secrets and variables → Actions → New repository secret**, name it `DOCKERHUB_TOKEN`, and paste the token as its value. The workflow logs in as `bmmtechs`; do not commit the token or put it in workflow code.

After a successful workflow run, pull the default-branch image with:

```sh
docker pull bmmtechs/videoconverter:latest
```

For an exact build, use the `sha-<full-commit-sha>` tag shown in the Actions run.

## Troubleshooting

- **Maven is not recognized:** install Maven and add its `bin` directory to `PATH`, then open a new Command Prompt.
- **JDK or Tomcat not found:** correct `JAVA_HOME` or `CATALINA_HOME` in the command block. Use Tomcat 9, not Tomcat 10 or later; this app uses the `javax.servlet` API.
- **FFmpeg/ffprobe not found:** add the directory containing both executables to `PATH`. Setting an `FFMPEG_PATH` variable alone is not sufficient for the current application.
- **Port 8080 is already in use:** stop the other service using that port or change Tomcat's HTTP connector port in `conf\server.xml`, then use the corresponding URL.
- **Upload or conversion fails:** confirm the input file is supported and under 2 GB, and check the Tomcat console for FFmpeg or application errors. Large videos may take longer; the conversion display reports processed media time and has no fixed 25-second timeout.

## Project layout

```text
src/
  main/
    java/com/videoconverter/
      model/       Request and format models
      service/     Format detection and FFmpeg conversion
      servlet/     Upload, conversion, download, and session endpoints
      util/        FFmpeg, file, and JSON helpers
    webapp/
      *.jsp        User interface and information pages
      WEB-INF/     Servlet and JSP configuration
pom.xml            Maven build configuration
Dockerfile         Docker build and Tomcat runtime
```
