# frozen_string_literal: true

apt_update

rsyslog_server 'default' do
  tcp_max_sessions 123
  bind '127.0.0.1'
  dir_group 'root'
  dir_create_mode '0750'
end
