# syntax=docker/dockerfile:1

FROM tomcat:10.1-jdk17-temurin AS build
WORKDIR /build
COPY music4u/music4u/src/main/java ./src
RUN mkdir -p classes \
    && find src -name '*.java' -print0 | xargs -0 javac -encoding UTF-8 -source 17 -target 17 \
       -cp "/usr/local/tomcat/lib/*" -d classes

FROM tomcat:10.1-jdk17-temurin
ENV UPLOAD_DIR=/data/uploads \
    CATALINA_OPTS="-Xms128m -Xmx512m -Dfile.encoding=UTF-8"

RUN rm -rf /usr/local/tomcat/webapps/* \
    && mkdir -p /usr/local/tomcat/webapps/ROOT /data/uploads/song/songFiles \
       /data/uploads/album/album_img /data/uploads/artist/artistImg \
       /data/uploads/user/profile-images

COPY --from=build /build/classes /usr/local/tomcat/webapps/ROOT/WEB-INF/classes
COPY music4u/music4u/src/main/webapp/ /usr/local/tomcat/webapps/ROOT/
RUN rm -f /usr/local/tomcat/webapps/ROOT/META-INF/context.xml \
    /usr/local/tomcat/webapps/ROOT/testing.jsp

COPY deploy/entrypoint.sh /usr/local/bin/music4u-entrypoint.sh
RUN chmod +x /usr/local/bin/music4u-entrypoint.sh

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/music4u-entrypoint.sh"]
CMD ["catalina.sh", "run"]
