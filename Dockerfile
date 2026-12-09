FROM registry.suse.com/bci/bci-base:15.7


# Install needed RPMs for HANA
RUN zypper --non-interactive in libatomic1 \
                                insserv-compat \
                                libnuma1 \
                                libaio1 \
                                libltdl7 \
                                gawk \
                                hostname \
                                unzip \
                                tar \
                                gzip \
                                vim \
                                iproute2 \
                                netcat \
				                procps \
                                python311 \
                                git-core \
                                screen

# Install env and tools
RUN cat << EOF > /root/.bashrc \
alias la="ls -al" \
PATH=$PATH:/usr/sap/HA0/HDB00/exe \
EOF


# Install Grafana Alloy
RUN rpm --import https://rpm.grafana.com/gpg.key && \
    zypper addrepo https://rpm.grafana.com grafana && \
    zypper --gpg-auto-import-keys refresh && \
    zypper --non-interactive install alloy && \
    zypper clean -a

# Install Blackbox exporter
RUN curl -O -L "https://github.com/prometheus/blackbox_exporter/releases/download/v0.24.0/blackbox_exporter-0.24.0.linux-amd64.tar.gz"
RUN tar xf blackbox_exporter-0.24.0.linux-amd64.tar.gz
RUN cp blackbox_exporter-0.24.0.linux-amd64/blackbox_exporter  /usr/bin
