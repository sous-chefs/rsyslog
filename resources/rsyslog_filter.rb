# frozen_string_literal: true

provides :rsyslog_filter
unified_mode true

use '_partial/_config'

property :filter_name, String, name_property: true, regex: /\A[\w.-]+\z/
property :priority, Integer, default: 40
property :field, String, equal_to: %w(msg programname hostname syslogtag), default: 'msg'
property :comparison, String, equal_to: %w(contains isequal startswith), default: 'contains'
property :pattern, String, regex: /\A[^[:cntrl:]]+\z/, required: [:create]
property :destination, String, regex: %r{\A/[\w./-]+\z}, required: [:create]

default_action :create

action_class do
  include Rsyslog::Cookbook::Helpers
end

[:create, :delete].each do |operation|
  action operation do
    execute 'validate_config' do
      command ['rsyslogd', '-N', '1', '-f', rsyslog_config_file]
      action :nothing
    end

    systemd_unit rsyslog_service_unit do
      action :nothing
    end

    file ::File.join(rsyslog_config_dir, "#{new_resource.priority}-filter-#{new_resource.filter_name}.conf") do
      if operation == :create
        value = new_resource.pattern.gsub(/["\\]/) { |char| "\\#{char}" }
        content %(:#{new_resource.field}, #{new_resource.comparison}, "#{value}" #{new_resource.destination}\n)
        owner new_resource.config_file_owner
        group new_resource.config_file_group
        mode new_resource.config_file_mode
      end
      action operation
      notifies :run, 'execute[validate_config]'
      notifies :restart, "systemd_unit[#{rsyslog_service_unit}]"
    end
  end
end
