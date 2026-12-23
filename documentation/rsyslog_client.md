# rsyslog_client

Configures rsyslog to forward logs to remote syslog servers.

## Actions

| Action     | Description                                                                |
| ---------- | -------------------------------------------------------------------------- |
| `:create`  | Installs/configures rsyslog and renders remote forwarding config. Default. |
| `:delete`  | Removes client forwarding config and the base service artifacts.           |
| `:start`   | Starts the rsyslog systemd unit.                                           |
| `:stop`    | Stops the rsyslog systemd unit.                                            |
| `:restart` | Restarts the rsyslog systemd unit.                                         |
| `:reload`  | Reloads the rsyslog systemd unit.                                          |

## Properties

| Property         | Type               | Default   | Description                                                                            |
| ---------------- | ------------------ | --------- | -------------------------------------------------------------------------------------- |
| `server_ip`      | String, Array, nil | `nil`     | Remote syslog host or hosts.                                                           |
| `server_search`  | String, nil        | `nil`     | Chef search query for remote servers.                                                  |
| `remote_logs`    | true, false        | `true`    | Whether to create forwarding config.                                                   |
| `custom_remote`  | Array              | `[]`      | Remote server hashes with `server`, `port`, `logs`, `protocol`, and `remote_template`. |
| `use_local_ipv4` | true, false        | `false`   | Use cloud local IPv4 from search results.                                              |

Also accepts the shared rsyslog configuration properties from `rsyslog_service`.

## Forwarding lifecycle

When no usable targets remain, Chef removes `49-remote.conf` and schedules
validation and restart. Setting `remote_logs false` does the same without
querying Chef search. Explicit and discovered addresses are combined in order,
skipping blanks and duplicates. IPv6 addresses may include square brackets.

Custom destinations accept string or symbol keys. In RELP mode, set
`relp_logs` and `relp_port` on individual destinations to override the
global selector and port. Existing TCP and UDP options stay independent.

## Examples

```ruby
rsyslog_client 'default' do
  server_ip '10.0.0.50'
end
```

```ruby
rsyslog_client 'default' do
  custom_remote [
    { 'server' => '10.0.0.45', 'logs' => 'auth.*,mail.*', 'port' => 555, 'protocol' => 'udp' },
  ]
end
```
