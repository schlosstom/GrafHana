# GrafHana

GrafHana (Grafana and HANA on docker) is a collection of docker containers for developing **queries** and **metrics** related to a HANA DB. 
The underlying system should have at least 16G of RAM and about 50 GB disk space. CPU for the HANA docker container is limited 
to 2.5 CPUs to avoid any high CPU pressure of the whole system (see docker-compose.yaml:limits: cpus: '2.5')

**Running docker-compose the following container will be created:**

  * hana01 
      * hana 2.0 (HANA installation source is needed - see below)
      * promtail
      * node-exporter

  * loki
      * grafana loki

  * prometheus
      * grafana prometheus
   
  * grafana
      * grafana dashboard



# Project structure

```

  ├── docker-compose.yaml
  ├── docker-compose.ext-logs.yaml
  ├── Dockerfile
  ├── grafana
  │   ├── data
  │   └── etc
  ├── hana
  │   ├── (DATA_UNITS)
  │   │   └── (HDB_SERVER_LINUX_X86_64)
  │   ├── promtail
  │   │   └── etc
  │   │       └── promtail.yml
  │   └── start.sh
  ├── loki
  │       ├── data
  │       └── loki.yaml
  ├── prometheus
  │       └── prometheus.yml
  ├── ext-logs
  │   ├── Dockerfile
  │   ├── etc
  │   │   ├── grafana
  │   │   │   └── grafana.ini
  │   │   ├── loki
  │   │   │   └── loki.yaml
  │   │   └── promtail
  │   │       └── promtail.yml
  │   └── grafana
  └──examples  
     ├── commands.txt
     ├── templateFile
     └── templateFile.xml

```

**Important:**  
The SAP HANA installation files (DATA_UNITS/HDB_SERVER_LINUX_X86_64) are not included.
They have to download and add separately.

---


# Preparation

  **The system to run all the container needs at least 16 GB RAM and about 50 GB of diskspace.**

  1. Clone the repository: **git clone https://gitlab.suse.de/tschloss/grafhana.git**

  2. Download and unpack the original HANA sources from SAP.

  3. Copy the files to the directory hana (see Directory structure above)  
     In our example we only need **DATA_UNIT/HDB_SERVER_LINUX_X86_64/** (it is about 4G).

  4. Because we install HANA in batch mode we have to create the config files first.  
     **./hdblcm --dump_configfile_template=templateFile --action install**  
     The file **templateFile** and **templateFile.xml** can be changed to you needs.    
     An example can be found in the folder example and can be used as well.   
		 In any case the files has to be placed under **hana/DATA_UNIT/HDB_SERVER_LINUX_X86_64/**.


# Deployment

  Run:  
  **docker-compose --compatibility up -d**

  **Note:** Running the first time the image **hana:latest** will be build based on the Docker file.  


# Usage

  * Grafana Dashboard:  
    **http://localhost:3000**

  * Grafana Prometheus:  
    **http://localhost:9090**

  * Exec into HANA:  
    **docker exec -it hana01 /bin/bash**

  * Progress of the HANA installation can be checked with:  
    **docker logs -f hana01**

  * Stop the whole stack  
    Run:  
	  **docker-compose --compatibility down**  
    The grafana config (including Dashboards, grafana.ini, etc) are persistent after stopping.  
    Also the config files prometheus.yml, promtail.yml and loki.yaml.  
    **Any  HANA DB changes will get lost.**


# Details

## Promtail
The config is currently collecting the following files:
(Label: **hostname=hana01**)

 *  stdout and stderr of each container.
 *  SAP tracefiles *.trc
 *  SAP logfiles *.log
 *  system_availability*.trc


## Improvements 
It is possible to run **docker commit hana hana2** after HANA is completely installed. This will create a copy of the current 
state of the hana container. It is then possible to use that copy as a new image with a **completely installed HANA**. 

The following steps are needed to get it permanent running with docker-compose:

1. Run the first time **docker-compose --compatibility up -d** like describe above.  
2. Wait until HANA is complete install.  
3. Run the command: **docker commit hana hana2** to get a new docker image.  
4. Stop the containers with **docker-compose --compatibility down**  
5. Change the following lines in docker-compose.yaml:  
			1. **image: hana:latest** to **image: hana2:latest**  
			2. **cd /src && cat templateFile.xml | ./hdblcm --action=inst....** to **su - ha0adm HDB start**  
6. Run **docker-compose --compatibility up -d**  
				
**Note** Please keep in mind that the HANA licence might expire after some weeks. 


# Using external logs with GrafHANA-ext (beta)
Especially for support it is often usefull to have an overview about different logs in a special timeframe. 
SAP is using a so called "HANA Full System Info Dump" (see SAP Note 2573880 - FAQ: SAP HANA Full System Info Dump)
for collecting data when something goes wrong and they need to analyse customer systems.
This dump provides also all the trace file from a special timeframe. The idea is to use **GrafHANA-ext** for analysing these traces 
as well. To gain first experiences in capturing offline traces and logs I've created two extra Docker container. One is a normal 
Grafana container (to separate it from the life monitoring) and the other one contains promtail, loki and logcli.

All logs should be placed in a subfolder under ext-logs/logs/ (for example: ext-logs/logs/**my-trace/**). There is a seperate docker-compose file to create and run these container.   
The following command will create and start **GrafHANA-ext**:

**docker-compose -f docker-compose.ext-logs.yaml up -d**

**Important:** At the moment **GrafHANA-ext** is a **Beta** version. 

Because Loki is original not created to capture older logs, you mind run into some problems, expecially in relation to timestamps.
There is also no dashboard available but is is possible to use the Explore function of Grafana. 
**GrafHANA-ext** might become an extra Git project in the future.

## Currently supported trace files:

 * system_availability_*.trc
 * nameserver*.trc
 * messages.txt (from supportconfig)



# Loki Dashboad examples
The original reason for GrafHana is to easy work on collecting loki queries and metrics for HANA. This capture
give some example but is not the complete and latest result. It should give more some examples on how to
use GrafHana. 

## Metric Examples
Please also take a look at the **promtail.yaml** file to understand all the labels.


Shows a Time series graph about started and stopped service selected by Service (indexserver, nameserver, ...)
```
sum(count_over_time({job="service-available", Action=~"service_started|service_stopped", Service="$service"}[4s])) by (Action)
```


Shows a Time series graph from the nameserver trace file selected by Units:
```
sum(count_over_time({host="hana01",job="nameserver-unit", Unit=~"$unit"}[10s])) by (Unit)
```


A time series graph for Normal Backup, LogBackup and errors from the file backup.log:
```
count_over_time({filename="/usr/sap/HA0/HDB00/hana01/trace/DB_HA0/backup.log"} |= "LOGBCKUP"[10s])
count_over_time({filename="/usr/sap/HA0/HDB00/hana01/trace/DB_HA0/backup.log"} |= "BACKUP"[10s])
count_over_time({filename="/usr/sap/HA0/HDB00/hana01/trace/DB_HA0/backup.log"} |= "error"[10s])
```

## Dashboard

![Screenshot](examples/2022-11-23-1669217208.png)


