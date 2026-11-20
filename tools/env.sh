# 공통 환경: Jena 경로·JAVA_HOME (source 해서 쓴다)
J=temp/tools/apache-jena-6.2.0/bin
[ -x $J/riot ] || bash tools/fetch-tools.sh >/dev/null
if [ -z "${JAVA_HOME:-}" ] && ! command -v java >/dev/null; then
  for d in "/c/Program Files/jdk-21" /usr/lib/jvm/java-21-openjdk /usr/lib/jvm/jre-21; do [ -d "$d" ] && export JAVA_HOME="$d" && break; done
fi
if [ -n "${JAVA_HOME:-}" ]; then jh="$JAVA_HOME"; command -v cygpath >/dev/null && jh=$(cygpath -u "$JAVA_HOME"); export PATH="$jh/bin:$PATH"; fi
