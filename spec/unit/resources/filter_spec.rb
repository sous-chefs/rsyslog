# frozen_string_literal: true

require 'spec_helper'

describe 'rsyslog filter and input lifecycle' do
  platform 'ubuntu', '24.04'
  step_into :rsyslog_filter, :rsyslog_file_input
  recipe do
    rsyslog_filter 'watcher' do
      pattern 'watcherout'
      destination '/var/log/watcherout'
    end
    rsyslog_filter 'quoted' do
      field 'programname'
      comparison 'isequal'
      pattern 'app "alpha"'
      destination '/var/log/app.log'
    end
    rsyslog_filter 'old' do
      action :delete
    end
    rsyslog_file_input 'retired' do
      action :delete
    end
  end

  it 'writes a numbered filter before default rules and quotes literal values' do
    is_expected.to render_file('/etc/rsyslog.d/40-filter-watcher.conf').with_content(':msg, contains, "watcherout" /var/log/watcherout')
    is_expected.to render_file('/etc/rsyslog.d/40-filter-quoted.conf').with_content(':programname, isequal, "app \"alpha\"" /var/log/app.log')
  end

  it 'deletes fragments without their creation properties and activates the change' do
    %w(40-filter-old 99-retired).each do |fragment|
      path = "/etc/rsyslog.d/#{fragment}.conf"
      is_expected.to delete_file(path)
      expect(chef_run.file(path)).to notify('execute[validate_config]').to(:run).delayed
      expect(chef_run.file(path)).to notify('systemd_unit[rsyslog.service]').to(:restart).delayed
    end
  end
end
