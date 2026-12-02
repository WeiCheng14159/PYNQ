# Set up some environment variables as /etc/environment
# isn't sourced in chroot

set -e
set -x

. /etc/environment
for f in /etc/profile.d/*.sh; do source $f; done

export HOME=/root
export BOARD=${PYNQ_BOARD}

cd /home/xilinx
mkdir -p jupyter_notebooks

# clone and then install extra packages
# Pinned to the commits current at the PYNQ v3.0.1 release (2022-10-21), the
# same versions as in the v3.0.1 prebuilt rootfs (PYNQ-Metadata 0.3.1,
# PYNQ-Utils 0.1.0). The unpinned default branches have since moved to
# releases that pull in pydantic 2.
python3 -m pip install --upgrade git+https://github.com/Xilinx/PYNQ-Metadata.git@146fb7a641887da9995375512eecd47f5b235c1e
python3 -m pip install --upgrade git+https://github.com/Xilinx/PYNQ-Utils.git@7bbd7def5f40929c1d9ee5d7d26260ecdb21976d

cd pynq_git
BOARD=${PYNQ_BOARD} PYNQ_JUPYTER_NOTEBOOKS=${PYNQ_JUPYTER_NOTEBOOKS} \
     python3 -m pip install dist/*.tar.gz --upgrade --no-deps --no-use-pep517
if [ -d notebooks ]; then
     cp -r notebooks/* ${PYNQ_JUPYTER_NOTEBOOKS}/
fi
cd ..

old_hostname=$(hostname)
pynq_hostname.sh
hostname $old_hostname
rm -rf jupyter_notebooks_*

cd /root

pynq_dir="$(pip3 show pynq | grep '^Location' | cut -d : -f 2)/pynq"
if [ ! -e /home/xilinx/pynq ]; then
  ln -s $pynq_dir /home/xilinx/pynq
fi
chown xilinx:xilinx /home/xilinx/REVISION
chown xilinx:xilinx -R /home/xilinx/pynq
chown xilinx:xilinx -R /home/xilinx/jupyter_notebooks
chown xilinx:xilinx -R $pynq_dir
