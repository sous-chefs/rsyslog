# rsyslog_filter

Route messages matching a literal value to a local log file. Other rules
continue to process the message. Declare the service first.

```ruby
rsyslog_service 'default'

rsyslog_filter 'watcher' do
  pattern 'watcherout'
  destination '/var/log/watcherout'
end
```

The default action creates `40-filter-watcher.conf` in the rsyslog drop-in
directory. Set `priority` to control ordering and `config_prefix` for a
custom configuration root. Use `:delete` with the same name and priority
to remove the filter. Both actions validate and restart rsyslog on change.

| Property | Default | Allowed values |
| --- | --- | --- |
| `field` | `msg` | `msg`, `hostname`, `programname`, `syslogtag` |
| `comparison` | `contains` | `contains`, `isequal`, `startswith` |
| `pattern` | Required on create | Nonempty literal without control characters |
| `destination` | Required on create | Absolute log file path using letters, digits, dots, underscores, slashes and hyphens |
