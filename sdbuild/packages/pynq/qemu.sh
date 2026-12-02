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
# Pinned to the commits AMD's v3.1.1 images were built with (PYNQ-Metadata
# 0.1.8, which itself pins pydantic 1.9.1; PYNQ-Utils 0.1.1). The unpinned
# default branches have since moved to releases that pull in pydantic 2.
python3 -m pip install --upgrade git+https://github.com/Xilinx/PYNQ-Metadata.git@1aa8e06d52091178d87e5a68a8f4dea0d36f961b
python3 -m pip install --upgrade git+https://github.com/Xilinx/PYNQ-Utils.git@2c0e0283acb3ddcb3d4092ac8cc5813a78c73b70

cd pynq_git
python3 -m pip install --upgrade setuptools==59.6.0 
BOARD=${PYNQ_BOARD} PYNQ_JUPYTER_NOTEBOOKS=${PYNQ_JUPYTER_NOTEBOOKS} \
     python3 -m pip install dist/*.tar.gz --upgrade --no-deps --no-use-pep517

# v3.1 - if using prebuilt SDIST, allow current pynq_git contents to
#        override the SDIST python files with current contents (--ignore-installed)
if [ -z "$REBUILD_PYNQ_SDIST" ]; then
    BOARD=${PYNQ_BOARD} PYNQ_JUPYTER_NOTEBOOKS=${PYNQ_JUPYTER_NOTEBOOKS} \
     python3 -m pip install . --upgrade --no-deps --no-use-pep517 --ignore-installed
fi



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
