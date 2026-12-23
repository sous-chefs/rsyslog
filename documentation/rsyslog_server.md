# rsyslog_server

Configures an rsyslog server that receives remote logs and writes per-host log files.

## Actions

| Action     | Description                                                                   |
| ---------- | ----------------------------------------------------------------------------- |
| `:create`  | Installs/configures rsyslog as a server and renders per-host config. Default. |
| `:delete`  | Removes server and service artifacts. Deletes received logs by default.       |
| `:start`   | Starts the rsyslog systemd unit.                                              |
| `:stop`    | Stops the rsyslog systemd unit.                                               |
| `:restart` | Restarts the rsyslog systemd unit.                                            |
| `:reload`  | Reloads the rsyslog systemd unit.                                             |

## Properties

| Property                   | Type        | Default                                | Description                                                  |
| -------------------------- | ----------- | -------------------------------------- | ------------------------------------------------------------ |
| `log_dir`                  | String      | `'/srv/rsyslog'`                       | Root directory for received logs.                            |
| `preserve_logs`            | true, false | `false`                                | Skip recursive removal of `log_dir` during `:delete`.        |
| `per_host_dir`             | String      | `'%$YEAR%/%$MONTH%/%$DAY%/%HOSTNAME%'` | Per-host path template.                                      |
| `allow_non_local`          | true, false | `false`                                | Whether non-local messages continue to lower-numbered rules. |
| `server_per_host_template` | String      | `'35-server-per-host.conf.erb'`        | Template source for per-host config.                         |
| `server_per_host_cookbook` | String      | `'rsyslog'`                            | Cookbook containing the per-host template.                   |

Also accepts the shared rsyslog configuration properties from `rsyslog_service`.

Set `bind` to the address on which to receive TCP (including TLS) and UDP
messages. The default `*` listens on all interfaces. The RELP listener is
configured separately. Per-host directories inherit `dir_group` and
`dir_create_mode`, independently of the group for log files.

Use `preserve_logs true` on the `:delete` action to keep received logs.
Choose a `log_dir` outside the service working and configuration directories,
which the service removes on deletion. Overlapping paths raise an error.

## Examples

```ruby
rsyslog_server 'default'
```

```ruby
rsyslog_server 'default' do
  protocol 'udptcp'
  port 5514
  tcp_max_sessions 500
  per_host_dir '%HOSTNAME%'
end
```
