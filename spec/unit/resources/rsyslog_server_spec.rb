# frozen_string_literal: true

require 'spec_helper'

describe 'rsyslog_server' do
  step_into :rsyslog_server, :rsyslog_service
  platform 'ubuntu', '24.04'

  context 'with default properties' do
    recipe do
      rsyslog_server 'default'
    end

    it { is_expected.to create_rsyslog_service('default').with(server: true) }
    it { is_expected.to create_directory('/srv/rsyslog').with(owner: 'syslog', group: 'adm', mode: '0755') }
    it { is_expected.to create_template('/etc/rsyslog.d/35-server-per-host.conf') }
    it { is_expected.to delete_file('/etc/rsyslog.d/49-remote.conf') }

    it do
      is_expected.to render_file('/etc/rsyslog.conf').with_content('input(type="imtcp" Port="514")')
      is_expected.to render_file('/etc/rsyslog.d/35-server-per-host.conf').with_content('/srv/rsyslog/%$YEAR%/%$MONTH%/%$DAY%/%HOSTNAME%/auth.log')
    end
  end

  context 'with UDP and custom TCP sessions' do
    recipe do
      rsyslog_server 'default' do
        protocol 'udptcp'
        bind '127.0.0.1'
        port 5514
        tcp_max_sessions 123
      end
    end

    it do
      is_expected.to render_file('/etc/rsyslog.conf').with_content('MaxSessions="123"')
      is_expected.to render_file('/etc/rsyslog.conf').with_content('input(type="imtcp" Port="5514" Address="127.0.0.1")')
      is_expected.to render_file('/etc/rsyslog.conf').with_content('Port="5514"')
    end
  end

  context 'with a TLS listener and per-host directory permissions' do
    recipe do
      rsyslog_server 'default' do
        bind '::1'
        port 6514
        enable_tls true
        tls_ca_file '/etc/ca.pem'
        tls_certificate_file '/etc/server.pem'
        tls_key_file '/etc/key.pem'
        dir_group 'logs'
        dir_create_mode '0750'
      end
    end

    it { is_expected.to render_file('/etc/rsyslog.conf').with_content('input(type="imtcp" Port="6514" Address="::1")') }
    it { is_expected.to render_file('/etc/rsyslog.d/35-server-per-host.conf').with_content('$DirGroup logs') }
    it { is_expected.to render_file('/etc/rsyslog.d/35-server-per-host.conf').with_content('$DirCreateMode 0750') }
    it { is_expected.to render_file('/etc/rsyslog.d/35-server-per-host.conf').with_content('$FileGroup adm') }
  end

  context 'when retaining received logs on removal' do
    recipe do
      rsyslog_server 'default' do
        preserve_logs true
        action :delete
      end
    end

    it { is_expected.not_to delete_directory('/srv/rsyslog') }
    it { is_expected.to delete_file('/etc/rsyslog.d/35-server-per-host.conf') }
  end

  context 'when logs would be removed by service cleanup' do
    recipe do
      rsyslog_server 'default' do
        log_dir '/data/work/archive'
        working_dir '/data/work'
        preserve_logs true
        action :delete
      end
    end

    it { expect { chef_run }.to raise_error(ArgumentError, /Cannot preserve logs/) }
  end

  context 'when removing logs by default' do
    recipe do
      rsyslog_server 'default' do
        action :delete
      end
    end

    it { is_expected.to delete_directory('/srv/rsyslog') }
  end

  context 'start action' do
    recipe do
      rsyslog_server 'default' do
        action :start
      end
    end

    it { is_expected.to start_systemd_unit('rsyslog.service') }
  end

  context 'stop action' do
    recipe do
      rsyslog_server 'default' do
        action :stop
      end
    end

    it { is_expected.to stop_systemd_unit('rsyslog.service') }
  end

  context 'restart action' do
    recipe do
      rsyslog_server 'default' do
        action :restart
      end
    end

    it { is_expected.to restart_systemd_unit('rsyslog.service') }
  end

  context 'reload action' do
    recipe do
      rsyslog_server 'default' do
        action :reload
      end
    end

    it { is_expected.to reload_systemd_unit('rsyslog.service') }
  end
end
