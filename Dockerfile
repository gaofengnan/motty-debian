FROM debian:bookworm

ARG motty_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG MOTTY_RELEASE

RUN mkdir -p /output/usr/share/doc/motty /output/DEBIAN

# Upstream's .deb, extracted by build_debian.sh: the binary (moved to
# usr/lib/motty, usr/bin/motty a symlink to it), the .desktop entry, hicolor
# icons and the shared-mime-info file
COPY ${MOTTY_RELEASE}/usr /output/usr/
COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/motty/
COPY output/changelog.Debian /output/usr/share/doc/motty/
COPY output/README.md /output/usr/share/doc/motty/

RUN sed -i "s/FULL_VERSION/${FULL_VERSION%_*}/" /output/usr/share/doc/motty/changelog.Debian \
 && gzip -9n /output/usr/share/doc/motty/changelog.Debian
RUN sed -i "s/motty_VERSION/$motty_VERSION/" /output/DEBIAN/control \
 && sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control \
 && sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

# Host umask leaks through COPY (trap 33): normalise the modes.
RUN chmod 755 /output/usr/lib/motty/motty /output/DEBIAN/postinst \
 && find /output/usr/share -type f -exec chmod 644 {} + \
 && find /output -type d -exec chmod 755 {} + \
 && chmod 644 /output/DEBIAN/control

RUN dpkg-deb --root-owner-group -Zxz --build /output /motty_${FULL_VERSION}.deb
