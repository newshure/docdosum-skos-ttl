# 공통 환경: Jena 경로·JAVA_HOME (source 해서 쓴다)
J=temp/tools/apache-jena-6.2.0/bin
[ -x $J/riot ] || bash tools/fetch-tools.sh >/dev/null
if [ -z "${JAVA_HOME:-}" ] && ! command -v java >/dev/null; then
  for d in "/c/Program Files/jdk-21" /usr/lib/jvm/java-21-openjdk /usr/lib/jvm/jre-21; do [ -d "$d" ] && export JAVA_HOME="$d" && break; done
fi
if [ -n "${JAVA_HOME:-}" ]; then jh="$JAVA_HOME"; command -v cygpath >/dev/null && jh=$(cygpath -u "$JAVA_HOME"); export PATH="$jh/bin:$PATH"; fi
# temp/tools 의 휴대용 JRE (설치본이 없을 때)
if [ -z "${JAVA_HOME:-}" ] && ! command -v java >/dev/null; then
  for d in "$PWD"/temp/tools/jdk-21*; do [ -d "$d/bin" ] && export JAVA_HOME="$d" PATH="$d/bin:$PATH" && break; done
fi
# Git Bash: Java 에는 Windows 형식 경로를 줘야 클래스 경로가 풀린다
if command -v cygpath >/dev/null; then export JENA_HOME=$(cygpath -m "$PWD/$(dirname $J)"); fi
