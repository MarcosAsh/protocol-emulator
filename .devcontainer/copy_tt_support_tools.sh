#! /bin/sh

if [ ! -e tt ] && [ ! -L tt ]; then
    cp -R /ttsetup/tt-support-tools tt && git -C tt pull --ff-only
fi
