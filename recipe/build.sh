#!/bin/bash

# FIXME:
# pythonw this should really be the compiled program Mac/Tools/pythonw.c
# note that PYTHONEXECUTABLE is used to fix argv[0] (see Modules/main.c)

# Install the bundle into python.app directly: a post-link script used to
# rename it from pythonapp, leaving the recorded package paths stale
# (see https://github.com/conda-forge/python.app-feedstock/issues/38)
APP_DIR=$PREFIX/python.app
mkdir $APP_DIR
cp -r $RECIPE_DIR/Contents $APP_DIR
MACOS_DIR=$APP_DIR/Contents/MacOS
mkdir -p $MACOS_DIR
ln -s ../../lib $APP_DIR/Contents/lib

# We used to copy over python, which could cause the Python binaries in
# the `python` and `python.app` packages to diverge, leading to issues
# (see https://github.com/conda-forge/python.app-feedstock/issues/8)
# Leave this line here for historical reasons.
# cp $PREFIX/bin/python $MACOS_DIR

# New approach: create a symlink, so the python binary used in `python.app`
# (and `pythonw`) will always be the one installed via the `python` package.
ln -s ../../../bin/python $MACOS_DIR/python

PYAPP=$PREFIX/bin/python.app
cat <<EOF >$PYAPP
#!/bin/bash
export PYTHONEXECUTABLE=$PREFIX/bin/python
$PREFIX/python.app/Contents/MacOS/python "\$@"
EOF
chmod +x $PYAPP

BIN=$PREFIX/bin
cd $BIN
cp python.app pythonw
