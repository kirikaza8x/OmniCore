# Official AWS Emulator image, built locally because AWS publishes no prebuilt image (checked 2026-12-10).
# Source: AWS Emulator User Guide, "Run the AWS Emulator in Docker" (docs.aws.amazon.com/emulator/latest/userguide/getting-started-docker.html).
# The RPM comes from the LTS "latest" channel, so the version is not pinned: note the version after the first build.
FROM public.ecr.aws/amazonlinux/amazonlinux:2023-minimal
# x86_64 on Intel/AMD; use aarch64 on Apple silicon and other Arm hosts (build arg EMULATOR_ARCH, env AWS_EMULATOR_ARCH).
ARG EMULATOR_ARCH=x86_64
ADD https://downloads.aws.com/aws-emulator/packages/aws-emulator/LTS/latest/aws-emulator-${EMULATOR_ARCH}.rpm /tmp/aws-emulator.rpm
RUN rpm -i /tmp/aws-emulator.rpm && rm /tmp/aws-emulator.rpm \
    && mkdir -p /home/emulator && chown 1000 /home/emulator
USER 1000
ENV HOME=/home/emulator EMULATOR_BIND_ADDRESS=0.0.0.0
ENTRYPOINT ["aws-emulator"]
