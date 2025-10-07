FROM alpine:latest
RUN apk add tree
RUN mkdir /download
# DIRECT LINK
ADD https://pecl.php.net/get/amqp-2.1.2.tgz /download/direct/
# TARGET FILE NAME THROUGH HEADER
ADD https://pecl.php.net/get/amqp /download/file-header

#LOCAL FILE
ADD amqp-2.1.2.tgz /download/local-amqp
RUN tree /download/
