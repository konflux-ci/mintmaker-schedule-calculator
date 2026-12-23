FROM registry.access.redhat.com/ubi10/python-312-minimal@sha256:137747497384b73e69bb9789d4ec0708d4119bd63cd730b0527758c6d57f42d4

WORKDIR /
# OpenShift preflight check requires licensing files under /licenses
COPY licenses/ licenses

WORKDIR /opt/app-root/src

USER 0
RUN microdnf install -y gcc-c++ make python3.12-devel pkgconf-pkg-config

COPY --chown=1001:0 pyproject.toml README.md requirements.txt ./
COPY --chown=1001:0 src ./src

USER 1001

RUN python -m pip install --no-cache-dir -r requirements.txt \
    && python -m pip install --no-cache-dir --no-deps .

# Labels
LABEL name="Mintmaker Schedule Calculator"
LABEL description="Calculates the schedule for Mintmaker"
LABEL io.k8s.description="Mintmaker Schedule Calculator"
LABEL io.k8s.display-name="mintmaker-schedule-calculator"
LABEL summary="Mintmaker Schedule Calculator"
LABEL com.redhat.component="mintmaker-schedule-calculator"

CMD ["python", "-m", "mintmaker_schedule_calculator"]
