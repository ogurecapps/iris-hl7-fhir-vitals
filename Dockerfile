FROM intersystems/irishealth-community:2026.1

USER root
WORKDIR /opt/vitals
RUN install -d -o ${ISC_PACKAGE_MGRUSER} -g ${ISC_PACKAGE_IRISGROUP} /opt/vitals /durable
COPY --chmod=755 deployment/ .
USER ${ISC_PACKAGE_MGRUSER}

COPY src src

SHELL ["./irissession.sh"]

RUN \
  do $system.OBJ.Load("./Installer.cls", "ck") \
  set sc = ##class(App.Installer).Setup()

SHELL ["/bin/bash", "-c"]
