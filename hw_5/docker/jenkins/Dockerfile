FROM maven:3.10.2-eclipse-temurin-17 AS jdk

FROM jenkins/jenkins:2.580.3-lts-jdk21
USER root
RUN apt-get update && apt-get install -y --no-install-recommends ansible-core openssh-client unzip \
    && rm -rf /var/lib/apt/lists/*
COPY --from=jdk /opt/java/openjdk /opt/jdk17
COPY --from=jdk /usr/share/maven /opt/maven
RUN curl -fsSL -o /tmp/allure.zip https://repo1.maven.org/maven2/io/qameta/allure/allure-commandline/2.46.2/allure-commandline-2.46.2.zip \
    && unzip -q /tmp/allure.zip -d /opt \
    && mv /opt/allure-2.46.2 /opt/allure \
    && rm /tmp/allure.zip
RUN mkdir /keys && chown jenkins:jenkins /keys
COPY entrypoint.sh /entrypoint.sh
COPY casc.yaml /casc/casc.yaml
RUN chmod +x /entrypoint.sh
USER jenkins
COPY plugins.txt /usr/share/jenkins/ref/plugins.txt
ENV JENKINS_UC_DOWNLOAD_URL=https://archives.jenkins.io/plugins
RUN jenkins-plugin-cli -f /usr/share/jenkins/ref/plugins.txt
ENV CASC_JENKINS_CONFIG=/casc/casc.yaml
ENV JAVA_OPTS=-Djenkins.install.runSetupWizard=false
ENTRYPOINT ["/usr/bin/tini", "--", "/entrypoint.sh"]
