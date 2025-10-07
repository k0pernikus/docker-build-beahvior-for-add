# Issue

ADD {remote_url} is not added if url does not contain file ending

This is an showcase for https://github.com/docker/cli/issues/6539

## Example

These link point (as of this writing) to the same file:

-  https://pecl.php.net/get/amqp
- https://pecl.php.net/get/amqp-2.1.2.tgz

```bash
curl -I https://pecl.php.net/get/amqp-2.1.2.tgz && curl -I  https://pecl.php.net/get/amqp
HTTP/2 200
server: myracloud
date: Tue, 07 Oct 2025 15:03:15 GMT
content-type: application/octet-stream
content-length: 118454
set-cookie: PHPSESSID=5elvgvco9l5n69rcgldmr8ba24; path=/
expires: Thu, 19 Nov 1981 08:52:00 GMT
cache-control: no-store, no-cache, must-revalidate
pragma: no-cache
content-disposition: attachment;filename=amqp-2.1.2.tgz
last-modified: Mon, 22 Jan 2024 10:49:51 GMT
etag: "1ceb6-63d8186bf87f4"

HTTP/2 200
server: myracloud
date: Tue, 07 Oct 2025 15:03:15 GMT
content-type: application/octet-stream
content-length: 118454
set-cookie: PHPSESSID=3negi6em2990np8i0143cuavnl; path=/
expires: Thu, 19 Nov 1981 08:52:00 GMT
cache-control: no-store, no-cache, must-revalidate
pragma: no-cache
content-disposition: attachment;filename=amqp-2.1.2.tgz
last-modified: Mon, 22 Jan 2024 10:49:51 GMT
etag: "1ceb6-63d8186bf87f4"
```

yet only

```dockerfile
ADD https://pecl.php.net/get/amqp-2.1.2.tgz /download/direct/
```

will be added while this won't be added:

```dockerfile
ADD https://pecl.php.net/get/amqp /download/file-header
```

During the build, there is no error or feedback that no file was actually added.

# Further confusion

I was under the assumption that ADD would both download the file and extract its content to the target.

This only happens on LOCAL files. Remote files are only downloaded. This is documented, but also very counterintuitive, as again: the log does not give any insight to the bevavior.

It is [documented](https://docs.docker.com/reference/dockerfile/#adding-local-tar-archives), but very confusing. 

## docker build output

```shell
$> docker --version && DOCKER_BUILDKIT=1 docker build . --no-cache  --progress=plain
Docker version 28.5.0, build 887030f
#0 building with "default" instance using docker driver

#1 [internal] load build definition from Dockerfile
#1 transferring dockerfile: 334B done
#1 DONE 0.0s

#2 [internal] load metadata for docker.io/library/alpine:latest
#2 DONE 1.0s

#3 [internal] load .dockerignore
#3 transferring context: 2B done
#3 DONE 0.0s

#4 [internal] load build context
#4 DONE 0.0s

#5 [1/7] FROM docker.io/library/alpine:latest@sha256:4bcff63911fcb4448bd4fdacec207030997caf25e9bea4045fa6c8c44de311d1
#5 CACHED

#6 [2/7] RUN apk add tree
#6 0.270 fetch https://dl-cdn.alpinelinux.org/alpine/v3.22/main/x86_64/APKINDEX.tar.gz
#6 0.437 fetch https://dl-cdn.alpinelinux.org/alpine/v3.22/community/x86_64/APKINDEX.tar.gz
#6 0.780 (1/1) Installing tree (2.2.1-r0)
#6 0.796 Executing busybox-1.37.0-r18.trigger
#6 0.800 OK: 7 MiB in 17 packages
#6 DONE 0.9s

#7 [3/7] RUN mkdir /download
#7 DONE 0.4s

#8 [5/7] ADD https://pecl.php.net/get/amqp /download/file-header
#8 ...

#9 [4/7] ADD https://pecl.php.net/get/amqp-2.1.2.tgz /download/direct/
#9 DONE 4.7s

#9 [4/7] ADD https://pecl.php.net/get/amqp-2.1.2.tgz /download/direct/
#9 CACHED

#8 [5/7] ADD https://pecl.php.net/get/amqp /download/file-header
#8 CACHED

#4 [internal] load build context
#4 transferring context: 37B done
#4 DONE 0.0s

#10 [4/7] ADD https://pecl.php.net/get/amqp-2.1.2.tgz /download/direct/
#10 DONE 0.0s

#11 [5/7] ADD https://pecl.php.net/get/amqp /download/file-header
#11 DONE 0.0s

#12 [6/7] ADD amqp-2.1.2.tgz /download/local-amqp
#12 DONE 0.1s

#13 [7/7] RUN tree /download/
#13 0.243 /download/
#13 0.244 ├── direct
#13 0.244 │   └── amqp-2.1.2.tgz
#13 0.244 ├── file-header
#13 0.244 └── local-amqp
#13 0.244     ├── amqp-2.1.2
#13 0.244     │   ├── CREDITS
#13 0.244     │   ├── LICENSE
#13 0.244     │   ├── amqp.c
#13 0.244     │   ├── amqp_basic_properties.c
#13 0.244     │   ├── amqp_basic_properties.h
#13 0.244     │   ├── amqp_channel.c
#13 0.244     │   ├── amqp_channel.h
#13 0.244     │   ├── amqp_connection.c
#13 0.244     │   ├── amqp_connection.h
#13 0.244     │   ├── amqp_connection_resource.c
#13 0.244     │   ├── amqp_connection_resource.h
#13 0.244     │   ├── amqp_decimal.c
#13 0.244     │   ├── amqp_decimal.h
#13 0.244     │   ├── amqp_envelope.c
#13 0.244     │   ├── amqp_envelope.h
#13 0.244     │   ├── amqp_envelope_exception.c
#13 0.244     │   ├── amqp_envelope_exception.h
#13 0.244     │   ├── amqp_exchange.c
#13 0.244     │   ├── amqp_exchange.h
#13 0.244     │   ├── amqp_methods_handling.c
#13 0.244     │   ├── amqp_methods_handling.h
#13 0.244     │   ├── amqp_queue.c
#13 0.244     │   ├── amqp_queue.h
#13 0.244     │   ├── amqp_timestamp.c
#13 0.244     │   ├── amqp_timestamp.h
#13 0.244     │   ├── amqp_type.c
#13 0.244     │   ├── amqp_type.h
#13 0.244     │   ├── amqp_value.c
#13 0.244     │   ├── amqp_value.h
#13 0.244     │   ├── benchmark.php
#13 0.244     │   ├── config.m4
#13 0.244     │   ├── config.w32
#13 0.244     │   ├── php_amqp.h
#13 0.244     │   ├── php_amqp_version.h
#13 0.244     │   ├── stubs
#13 0.244     │   │   ├── AMQP.php
#13 0.244     │   │   ├── AMQPBasicProperties.php
#13 0.244     │   │   ├── AMQPChannel.php
#13 0.244     │   │   ├── AMQPChannelException.php
#13 0.244     │   │   ├── AMQPConnection.php
#13 0.244     │   │   ├── AMQPConnectionException.php
#13 0.244     │   │   ├── AMQPDecimal.php
#13 0.244     │   │   ├── AMQPEnvelope.php
#13 0.244     │   │   ├── AMQPEnvelopeException.php
#13 0.244     │   │   ├── AMQPException.php
#13 0.244     │   │   ├── AMQPExchange.php
#13 0.244     │   │   ├── AMQPExchangeException.php
#13 0.245     │   │   ├── AMQPQueue.php
#13 0.245     │   │   ├── AMQPQueueException.php
#13 0.245     │   │   ├── AMQPTimestamp.php
#13 0.245     │   │   ├── AMQPValue.php
#13 0.245     │   │   └── AMQPValueException.php
#13 0.245     │   └── tests
#13 0.245     │       ├── 003-channel-consumers.phpt
#13 0.245     │       ├── 004-queue-consume-nested.phpt
#13 0.245     │       ├── 004-queue-consume-orphaned.phpt
#13 0.245     │       ├── _test_helpers.php.inc
#13 0.245     │       ├── amqp_version.phpt
#13 0.245     │       ├── amqpbasicproperties.phpt
#13 0.245     │       ├── amqpbasicproperties_nullability.phpt
#13 0.245     │       ├── amqpchannel_basicRecover.phpt
#13 0.245     │       ├── amqpchannel_close.phpt
#13 0.245     │       ├── amqpchannel_confirmSelect.phpt
#13 0.245     │       ├── amqpchannel_construct_basic.phpt
#13 0.245     │       ├── amqpchannel_construct_ini_global_prefetch_count.phpt
#13 0.245     │       ├── amqpchannel_construct_ini_global_prefetch_size.phpt
#13 0.245     │       ├── amqpchannel_construct_ini_prefetch_count.phpt
#13 0.245     │       ├── amqpchannel_construct_ini_prefetch_size.phpt
#13 0.245     │       ├── amqpchannel_getChannelId.phpt
#13 0.245     │       ├── amqpchannel_get_connection.phpt
#13 0.245     │       ├── amqpchannel_multi_channel_connection.phpt
#13 0.245     │       ├── amqpchannel_set_global_prefetch_count.phpt
#13 0.245     │       ├── amqpchannel_set_global_prefetch_size.phpt
#13 0.245     │       ├── amqpchannel_set_prefetch_and_global_prefetch_count.phpt
#13 0.245     │       ├── amqpchannel_set_prefetch_and_global_prefetch_size.phpt
#13 0.245     │       ├── amqpchannel_set_prefetch_count.phpt
#13 0.245     │       ├── amqpchannel_set_prefetch_size.phpt
#13 0.245     │       ├── amqpchannel_slots_usage.phpt
#13 0.245     │       ├── amqpchannel_validation.phpt
#13 0.245     │       ├── amqpchannel_var_dump.phpt
#13 0.245     │       ├── amqpconnection_connect_login_failure.phpt
#13 0.245     │       ├── amqpconnection_connection_getters.phpt
#13 0.245     │       ├── amqpconnection_construct_basic.phpt
#13 0.245     │       ├── amqpconnection_construct_ini_read_timeout.phpt
#13 0.245     │       ├── amqpconnection_construct_ini_timeout.phpt
#13 0.245     │       ├── amqpconnection_construct_ini_timeout_and_read_timeout.phpt
#13 0.245     │       ├── amqpconnection_construct_ini_timeout_default.phpt
#13 0.245     │       ├── amqpconnection_construct_params_by_value.phpt
#13 0.245     │       ├── amqpconnection_construct_with_connect_timeout.phpt
#13 0.245     │       ├── amqpconnection_construct_with_connection_name.phpt
#13 0.245     │       ├── amqpconnection_construct_with_limits.phpt
#13 0.245     │       ├── amqpconnection_construct_with_rpc_timeout.phpt
#13 0.245     │       ├── amqpconnection_construct_with_timeout.phpt
#13 0.245     │       ├── amqpconnection_construct_with_timeout_and_read_timeout.phpt
#13 0.245     │       ├── amqpconnection_construct_with_verify_false.phpt
#13 0.245     │       ├── amqpconnection_construct_with_write_timeout.phpt
#13 0.245     │       ├── amqpconnection_getUsedChannels.phpt
#13 0.245     │       ├── amqpconnection_heartbeat.phpt
#13 0.245     │       ├── amqpconnection_heartbeat_with_consumer.phpt
#13 0.245     │       ├── amqpconnection_heartbeat_with_persistent.phpt
#13 0.245     │       ├── amqpconnection_nullable_setters.phpt
#13 0.245     │       ├── amqpconnection_persistent_construct_basic.phpt
#13 0.245     │       ├── amqpconnection_persistent_in_use.phpt
#13 0.245     │       ├── amqpconnection_persistent_reusable.phpt
#13 0.245     │       ├── amqpconnection_setConnectionName.phpt
#13 0.245     │       ├── amqpconnection_setHost.phpt
#13 0.245     │       ├── amqpconnection_setLogin.phpt
#13 0.245     │       ├── amqpconnection_setPassword.phpt
#13 0.245     │       ├── amqpconnection_setPort_int.phpt
#13 0.245     │       ├── amqpconnection_setPort_out_of_range.phpt
#13 0.245     │       ├── amqpconnection_setPort_string.phpt
#13 0.245     │       ├── amqpconnection_setReadTimeout_float.phpt
#13 0.245     │       ├── amqpconnection_setReadTimeout_int.phpt
#13 0.245     │       ├── amqpconnection_setReadTimeout_out_of_range.phpt
#13 0.245     │       ├── amqpconnection_setReadTimeout_string.phpt
#13 0.245     │       ├── amqpconnection_setRpcTimeout_float.phpt
#13 0.245     │       ├── amqpconnection_setRpcTimeout_int.phpt
#13 0.245     │       ├── amqpconnection_setRpcTimeout_out_of_range.phpt
#13 0.245     │       ├── amqpconnection_setRpcTimeout_string.phpt
#13 0.245     │       ├── amqpconnection_setSaslMethod.phpt
#13 0.245     │       ├── amqpconnection_setSaslMethod_invalid.phpt
#13 0.245     │       ├── amqpconnection_setTimeout_deprecated.phpt
#13 0.245     │       ├── amqpconnection_setTimeout_float.phpt
#13 0.245     │       ├── amqpconnection_setTimeout_int.phpt
#13 0.245     │       ├── amqpconnection_setTimeout_out_of_range.phpt
#13 0.245     │       ├── amqpconnection_setTimeout_string.phpt
#13 0.245     │       ├── amqpconnection_setVhost.phpt
#13 0.245     │       ├── amqpconnection_setWriteTimeout_float.phpt
#13 0.245     │       ├── amqpconnection_setWriteTimeout_int.phpt
#13 0.245     │       ├── amqpconnection_setWriteTimeout_out_of_range.phpt
#13 0.245     │       ├── amqpconnection_setWriteTimeout_string.phpt
#13 0.245     │       ├── amqpconnection_tls_basic.phpt
#13 0.245     │       ├── amqpconnection_tls_mtls.phpt
#13 0.245     │       ├── amqpconnection_tls_sasl.phpt
#13 0.245     │       ├── amqpconnection_toomanychannels.phpt
#13 0.245     │       ├── amqpconnection_validation.phpt
#13 0.245     │       ├── amqpconnection_var_dump.phpt
#13 0.245     │       ├── amqpdecimal.phpt
#13 0.245     │       ├── amqpenvelope_construct.phpt
#13 0.245     │       ├── amqpenvelope_get_accessors.phpt
#13 0.245     │       ├── amqpenvelope_var_dump.phpt
#13 0.245     │       ├── amqpexchange-declare-segfault.phpt
#13 0.245     │       ├── amqpexchange_attributes.phpt
#13 0.245     │       ├── amqpexchange_bind.phpt
#13 0.245     │       ├── amqpexchange_bind_with_arguments.phpt
#13 0.246     │       ├── amqpexchange_bind_without_key.phpt
#13 0.246     │       ├── amqpexchange_bind_without_key_with_arguments.phpt
#13 0.246     │       ├── amqpexchange_channel_refcount.phpt
#13 0.246     │       ├── amqpexchange_construct_basic.phpt
#13 0.246     │       ├── amqpexchange_declare_basic.phpt
#13 0.246     │       ├── amqpexchange_declare_existent.phpt
#13 0.246     │       ├── amqpexchange_declare_with_stalled_reference.phpt
#13 0.246     │       ├── amqpexchange_declare_without_name.phpt
#13 0.246     │       ├── amqpexchange_declare_without_type.phpt
#13 0.246     │       ├── amqpexchange_delete_default_exchange.phpt
#13 0.246     │       ├── amqpexchange_delete_null_name.phpt
#13 0.246     │       ├── amqpexchange_get_channel.phpt
#13 0.246     │       ├── amqpexchange_get_connection.phpt
#13 0.246     │       ├── amqpexchange_invalid_type.phpt
#13 0.246     │       ├── amqpexchange_name.phpt
#13 0.246     │       ├── amqpexchange_publish_basic.phpt
#13 0.246     │       ├── amqpexchange_publish_confirms.phpt
#13 0.246     │       ├── amqpexchange_publish_confirms_consume.phpt
#13 0.246     │       ├── amqpexchange_publish_empty_routing_key.phpt
#13 0.246     │       ├── amqpexchange_publish_mandatory.phpt
#13 0.246     │       ├── amqpexchange_publish_mandatory_consume.phpt
#13 0.246     │       ├── amqpexchange_publish_mandatory_multiple_channels_pitfall.phpt
#13 0.246     │       ├── amqpexchange_publish_null_routing_key.phpt
#13 0.246     │       ├── amqpexchange_publish_with_decimal_header.phpt
#13 0.246     │       ├── amqpexchange_publish_with_null.phpt
#13 0.246     │       ├── amqpexchange_publish_with_properties.phpt
#13 0.246     │       ├── amqpexchange_publish_with_properties_ignore_num_header.phpt
#13 0.246     │       ├── amqpexchange_publish_with_properties_ignore_unsupported_header_values.phpt
#13 0.246     │       ├── amqpexchange_publish_with_properties_nested_header.phpt
#13 0.246     │       ├── amqpexchange_publish_with_properties_user_id_failure.phpt
#13 0.246     │       ├── amqpexchange_publish_with_timestamp_header.phpt
#13 0.246     │       ├── amqpexchange_publish_xdeath.phpt
#13 0.246     │       ├── amqpexchange_setArgument.phpt
#13 0.246     │       ├── amqpexchange_set_flag.phpt
#13 0.246     │       ├── amqpexchange_set_flags.phpt
#13 0.246     │       ├── amqpexchange_type.phpt
#13 0.246     │       ├── amqpexchange_unbind.phpt
#13 0.246     │       ├── amqpexchange_unbind_with_arguments.phpt
#13 0.246     │       ├── amqpexchange_unbind_without_key.phpt
#13 0.246     │       ├── amqpexchange_unbind_without_key_with_arguments.phpt
#13 0.246     │       ├── amqpexchange_var_dump.phpt
#13 0.246     │       ├── amqpqueue-cancel-no-consumers.phpt
#13 0.246     │       ├── amqpqueue_attributes.phpt
#13 0.246     │       ├── amqpqueue_bind_basic.phpt
#13 0.246     │       ├── amqpqueue_bind_basic_empty_routing_key.phpt
#13 0.246     │       ├── amqpqueue_bind_basic_headers_arguments.phpt
#13 0.246     │       ├── amqpqueue_bind_null_routing_key.phpt
#13 0.246     │       ├── amqpqueue_cancel.phpt
#13 0.246     │       ├── amqpqueue_construct_basic.phpt
#13 0.246     │       ├── amqpqueue_consume_basic.phpt
#13 0.246     │       ├── amqpqueue_consume_multiple.phpt
#13 0.246     │       ├── amqpqueue_consume_multiple_no_doubles.phpt
#13 0.246     │       ├── amqpqueue_consume_nonexistent.phpt
#13 0.246     │       ├── amqpqueue_consume_null_consumer_key.phpt
#13 0.246     │       ├── amqpqueue_consume_timeout.phpt
#13 0.246     │       ├── amqpqueue_declare_basic.phpt
#13 0.246     │       ├── amqpqueue_declare_with_arguments.phpt
#13 0.246     │       ├── amqpqueue_declare_with_stalled_reference.phpt
#13 0.246     │       ├── amqpqueue_delete_basic.phpt
#13 0.246     │       ├── amqpqueue_empty_name.phpt
#13 0.246     │       ├── amqpqueue_get_basic.phpt
#13 0.246     │       ├── amqpqueue_get_channel.phpt
#13 0.246     │       ├── amqpqueue_get_connection.phpt
#13 0.246     │       ├── amqpqueue_get_empty_body.phpt
#13 0.246     │       ├── amqpqueue_get_headers.phpt
#13 0.246     │       ├── amqpqueue_get_nonexistent.phpt
#13 0.246     │       ├── amqpqueue_headers_with_bool.phpt
#13 0.246     │       ├── amqpqueue_headers_with_float.phpt
#13 0.246     │       ├── amqpqueue_headers_with_null.phpt
#13 0.246     │       ├── amqpqueue_nack.phpt
#13 0.246     │       ├── amqpqueue_nested_arrays.phpt
#13 0.246     │       ├── amqpqueue_nested_headers.phpt
#13 0.246     │       ├── amqpqueue_purge_basic.phpt
#13 0.246     │       ├── amqpqueue_recover.phpt
#13 0.246     │       ├── amqpqueue_setArgument.phpt
#13 0.246     │       ├── amqpqueue_setFlags.phpt
#13 0.246     │       ├── amqpqueue_unbind_basic_empty_routing_key.phpt
#13 0.246     │       ├── amqpqueue_unbind_basic_headers_arguments.phpt
#13 0.246     │       ├── amqpqueue_var_dump.phpt
#13 0.246     │       ├── amqptimestamp.phpt
#13 0.246     │       ├── bug_17831.phpt
#13 0.246     │       ├── bug_19707.phpt
#13 0.246     │       ├── bug_19840.phpt
#13 0.246     │       ├── bug_351.phpt
#13 0.246     │       ├── bug_385.phpt
#13 0.246     │       ├── bug_61533.phpt
#13 0.246     │       ├── bug_62354.phpt
#13 0.246     │       ├── bug_gh147.phpt
#13 0.246     │       ├── bug_gh155_direct_reply_to.phpt
#13 0.246     │       ├── bug_gh50-1.phpt
#13 0.246     │       ├── bug_gh50-2.phpt
#13 0.246     │       ├── bug_gh50-3.phpt
#13 0.246     │       ├── bug_gh50-4.phpt
#13 0.246     │       ├── bug_gh53-2.phpt
#13 0.246     │       ├── bug_gh53.phpt
#13 0.246     │       ├── bug_gh72-1.phpt
#13 0.246     │       ├── bug_gh72-2.phpt
#13 0.246     │       ├── ini_validation_failure.phpt
#13 0.246     │       ├── package-version.phpt
#13 0.246     │       ├── serialize-custom-amqpvalue-errors.phpt
#13 0.246     │       ├── serialize-custom-amqpvalue.phpt
#13 0.246     │       └── testtest.phpt
#13 0.246     └── package.xml
#13 0.246
#13 0.246 6 directories, 248 files
#13 DONE 0.3s

#14 exporting to image
#14 exporting layers 0.1s done
#14 writing image sha256:ca965c4e6573f290afb59a637da72d796605ef270ee7add4eb3f7565df2f5dfd done
#14 DONE 0.1s

```

