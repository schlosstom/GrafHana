![GrafHana logo](examples/logo01.png)

GrafHana (Grafana and HANA on docker) is a collection of docker containers for developing **queries** and **metrics** related to a HANA DB. 



# Why GrafHana:

  * Easy to deploy within 15 min.
  * A Laptop with >= 16 GB of RAM is enough.
  * CPUs are limited to 2.5 to not decrease the overall performance of the system to much. 
  * All Grafana components are already pre-configured and can be used out of the box.
  * GrafHana is using template files for the installation. No interaction during the installation is needed at all.  
  * Beside docker, no other special packages are needed on the system.
  * Persistent volumes are used to not lose any data. (Grafana components only)
 

# Containers

  * hana01 
      * hana 2.0 (HANA installation source is needed - see below)
      * promtail
      * node-exporter
      * grafana loki

  * prometheus
      * grafana prometheus
   
  * loki
      * grafana loki 

  * grafana
      * grafana dashboard

  * alertmanager
      * alertmanager for e.g. email notify 


# Project structure (shortened)

```
├── conf
│   ├── grafana.ini
│   ├── loki
│   │   ├── loki.yaml
│   │   └── rules
│   │       └── rules.yml
|   ├── alertmanager.yml.edit_me
│   ├── prometheus-rules.yml
│   ├── prometheus.yml
│   └── promtail.yml
├── docker-compose.yaml
├── Dockerfile
├── examples
│  [...] 
│   ├── commands.md
│   ├── logo01.png
│   ├── templateFile
│   └── templateFile.xml
├── grafana
│   └── data
│       └── grafana.db
└── README.md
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

  4. Because we install HANA in batch mode we need two templateFiles:

        * **templateFile.xml** containing the HANA configuration.
        * **tempateFile** where all the passwords are stored.

     Already prepared example files can be find in the folder [example](examples/)
     
     To create the config files from scratch the following command is needed:  
     **./hdblcm --dump_configfile_template=templateFile --action install**

     In any case the files has to be placed under **hana/DATA_UNIT/HDB_SERVER_LINUX_X86_64/**

  5. Edit and rename the file alertmanager.yml.edit_me to you needs.


# Deployment

  Run:  
  **docker-compose --compatibility up -d**

  **Note:** Running the first time the image **hana:latest** will be build based on the Docker file.  


# Usage

  * Grafana Dashboard:  
    **http://localhost:3000**

  * Grafana Prometheus:  
    **http://localhost:9090**

  * Alertmanager:
    **http://localhost:9093**   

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
  
Default password for HANA is **Suse1234**


# Details

## Promtail
The config is currently collecting the following files:
(Label: **hostname=hana01**)

 *  stdout and stderr of each container.
 *  SAP tracefiles *.trc
 *  SAP logfiles *.log
 *  system_availability*.trc


## Improvements 
It is possible to run **docker commit** after HANA is completely installed. This will create a copy of the current 
state of the hana container. It is then possible to use that copy as a new image with a **completely installed HANA**. 

The following steps are needed to get it permanent running with docker-compose:

1. Run the first time **docker-compose --compatibility up -d** like describe above.  
2. Wait until HANA is complete install.  
3. Run the command: **docker commit hana01 hana2** to get a new docker image.  
4. Stop the containers with **docker-compose --compatibility down**  
5. Change the following lines in docker-compose.yaml:  
			1. **image: hana:latest** to **image: hana2:latest**  
			2. **cd /src && cat templateFile.xml | ./hdblcm --action=inst....** to **su - ha0adm HDB start**  
6. Run **docker-compose --compatibility up -d**  
				
**Note** Please keep in mind that the HANA licence might expire after some weeks. 


# Using external logs with GrafHANA

This feature has been moved to a separate project.
Please see new repository called: [Grafhista](https://gitlab.suse.de/tschloss/grafhista).


