#!/bin/sh

source /etc/profile

if [ ! -z "$TIME_ZONE" ]; then
	zone_file_path="/usr/share/zoneinfo/${TIME_ZONE}"

	if [ -f "$zone_file_path" ]; then
		install ${zone_file_path} /etc/localtime
		echo $TIME_ZONE > /etc/timezone
	else
	    echo "Invalid time zone: ${TIME_ZONE}"
	    exit 1;
	fi
fi

ulimit -n 655350
ulimit -u 655350

CATALINA_BASE="/usr/local/apache-tomcat"
CONFIG_DIR="${CATALINA_BASE}/conf"
CONFIG_FILE="${CONFIG_DIR}/server.xml"

function replace_variables() {
	perl -i -0pe 's/<!--\s*<Executor name="tomcatThreadPool".*?-->/<Executor name="tomcatThreadPool" namePrefix="catalina-exec-" minSpareThreads="'${THREAD_POOL_MIN_SPARETHREADS}'" maxThreads="'${THREAD_POOL_MAX_THREADS}'" maxQueueSize="'${THREAD_POOL_MAX_QUEUE_SIZE}'" maxIdleTime="'${THREAD_POOL_MAX_IDLE_TIME}'" \/>/gs' ${CONFIG_FILE}
	perl -i -0pe 's/<Connector port="8080" protocol="HTTP\/1\.1"\s+connectionTimeout="20000"\s+redirectPort="8443" \/>/<Connector port="8080" protocol="org.apache.coyote.http11.Http11NioProtocol" connectionTimeout="'${CONNECTOR_CONNECTION_TIMEOUT}'" maxKeepAliveRequests="'${CONNECTOR_MAX_KEEPALIVE_REQUESTS}'" acceptCount="'${cCONNECTOR_ACCEPT_COUNT}'" executor="tomcatThreadPool" executorTerminationTimeoutMillis="'${EXECUTOR_TERMINATION_TIMEOUT_MILLIS}'" tcpNoDelay="true" redirectPort="8443" maxParameterCount="1000" useSendfile="true" URIEncoding="UTF-8" \/>/s' ${CONFIG_FILE}
	perl -i -0pe 's/<Host name="localhost"\s+appBase="webapps"\s+unpackWARs="true" autoDeploy="true">/<Host name="localhost" appBase="\/data\/project" unpackWARs="true" autoDeploy="true">\n        <Context path="" docBase="\/data\/project\/webapp.war" crossContext="true" \/>/g' ${CONFIG_FILE}
	perl -i -0pe 's{<Valve className="org\.apache\.catalina\.valves\.AccessLogValve"\s+directory="logs"\s+prefix="localhost_access_log"\s+suffix="\.txt"\s+pattern="%h %l %u %t &quot;%r&quot; %s %b" \/>}{<Valve className="org.apache.catalina.valves.AccessLogValve" directory="/var/log/apache-tomcat" prefix="localhost.access" suffix=".log" pattern="%h %l %u %t &quot;%r&quot; %s %b" />}gs' ${CONFIG_FILE}
}

install -d -m 0755 ${CATALINA_TMPDIR}

replace_variables

echo '#!/bin/sh' > ${CATALINA_BASE}/bin/setenv.sh
echo 'export CATALINA_OPTS="-Dcatalina.connector.bufferSize='${CONNECTOR_BUFFER_SIZE}'"' >> ${CATALINA_BASE}/bin/setenv.sh
echo 'export CATALINA_OUT=/dev/stdout' >> ${CATALINA_BASE}/bin/setenv.sh
echo 'export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:/usr/local/apache-tomcat-native/lib' >> ${CATALINA_BASE}/bin/setenv.sh

exec "$@"