# frozen_string_literal: true

require 'spec_helper'

describe 'rsyslog forwarding' do
  step_into :rsyslog_client
  platform 'ubuntu', '24.04'

  context 'when discovery returns no servers' do
    recipe do
      rsyslog_client 'empty' do
        server_search 'role:syslog'
      end
    end

    before { stub_search(:node, 'role:syslog').and_return([]) }

    it 'removes stale forwarding and schedules validation before restart' do
      is_expected.to delete_file('/etc/rsyslog.d/49-remote.conf')
      file = chef_run.file('/etc/rsyslog.d/49-remote.conf')
      expect(file).to notify('execute[validate_config]').to(:run).delayed
      expect(file).to notify('systemd_unit[rsyslog.service]').to(:restart).delayed
    end
  end

  context 'when disabled' do
    recipe do
      rsyslog_client 'disabled' do
        remote_logs false
        server_search 'unavailable'
        server_ip '192.0.2.1'
      end
    end

    it { is_expected.to delete_file('/etc/rsyslog.d/49-remote.conf') }
  end

  context 'with duplicate and missing endpoints' do
    recipe do
      rsyslog_client 'mixed' do
        server_ip ['192.0.2.1', nil, ' ', '192.0.2.1', '2001:db8::1']
        custom_remote [{ server: 'logs.example.org', logs: 'mail.*', protocol: 'udp' }]
      end
    end

    it 'renders only distinct usable targets in order' do
      servers = chef_run.template('/etc/rsyslog.d/49-remote.conf').variables[:servers]
      expect(servers.map { |entry| entry['server'] }).to eq(%w(192.0.2.1 [2001:db8::1] logs.example.org))
      is_expected.to render_file('/etc/rsyslog.d/49-remote.conf').with_content('*.* @@[2001:db8::1]:514')
      is_expected.to render_file('/etc/rsyslog.d/49-remote.conf').with_content('mail.* @logs.example.org:514')
    end
  end

  context 'with RELP destinations' do
    recipe do
      rsyslog_client 'relp' do
        server_ip '192.0.2.1'
        use_relp true
        relp_port 20515
        custom_remote [{ 'server' => 'other', 'relp_port' => 6000, 'relp_logs' => 'auth.*' }]
      end
    end

    it 'honours custom selectors and ports without changing the default target' do
      is_expected.to render_file('/etc/rsyslog.d/49-remote.conf').with_content('*.* :omrelp:192.0.2.1:20515')
      is_expected.to render_file('/etc/rsyslog.d/49-remote.conf').with_content('auth.* :omrelp:other:6000')
    end
  end
end
