# frozen_string_literal: true

require 'spec_helper'

describe 'rsyslog_file_input' do
  step_into :rsyslog_file_input, :rsyslog_service
  platform 'ubuntu', '24.04'

  context 'with default properties' do
    recipe do
      rsyslog_service 'default'

      rsyslog_file_input 'test-file' do
        file '/var/log/boot.log'
      end
    end

    it { is_expected.to create_template('/etc/rsyslog.d/99-test-file.conf') }

    it do
      is_expected.to render_file('/etc/rsyslog.d/99-test-file.conf').with_content('File="/var/log/boot.log"')
      is_expected.to render_file('/etc/rsyslog.d/99-test-file.conf').with_content('Tag="test-file:"')
    end
  end

  context 'with explicit permissions' do
    recipe do
      rsyslog_service 'default'
      rsyslog_file_input 'custom' do
        file '/var/log/boot.log'
        config_file_mode '0640'
        config_file_group 'adm'
      end
    end

    it { is_expected.to create_template('/etc/rsyslog.d/99-custom.conf').with(mode: '0640', group: 'adm') }
    it { is_expected.to create_template_if_missing('/etc/rsyslog.d/35-imfile.conf').with(mode: '0640', group: 'adm') }
  end

  context 'with legacy config style' do
    recipe do
      rsyslog_service 'default' do
        config_style 'legacy'
      end

      rsyslog_file_input 'test-file' do
        file '/var/log/boot.log'
        config_style 'legacy'
      end
    end

    it { is_expected.to render_file('/etc/rsyslog.d/99-test-file.conf').with_content('$InputFileStateFile test-file') }
  end

  context 'when updating the shared module settings' do
    recipe do
      rsyslog_file_input 'custom' do
        file '/var/log/app.log'
        imfile_parameters 'PollingInterval' => 7
      end
    end

    it { is_expected.to create_template('/etc/rsyslog.d/35-imfile.conf') }
    it { is_expected.to render_file('/etc/rsyslog.d/35-imfile.conf').with_content('PollingInterval="7"') }

    it 'validates and applies changes to the module even when input files are unchanged' do
      module_file = chef_run.template('/etc/rsyslog.d/35-imfile.conf')
      expect(module_file).to notify('execute[validate_config]').to(:run).delayed
      expect(module_file).to notify('systemd_unit[rsyslog.service]').to(:restart).delayed
    end
  end

  context 'with a separate tag' do
    recipe do
      rsyslog_file_input 'app-a' do
        file '/var/log/a.log'
        input_tag 'application'
      end

      rsyslog_file_input 'app-b' do
        file '/var/log/b.log'
        input_tag 'application'
        config_style 'legacy'
      end
    end

    it { is_expected.to render_file('/etc/rsyslog.d/99-app-a.conf').with_content('Tag="application:"') }
    it { is_expected.to render_file('/etc/rsyslog.d/99-app-b.conf').with_content('$InputFileTag application:') }
    it { is_expected.to render_file('/etc/rsyslog.d/99-app-b.conf').with_content('$InputFileStateFile app-b') }
  end

  context 'delete action' do
    recipe do
      rsyslog_file_input 'test-file' do
        file '/var/log/boot.log'
        action :delete
      end
    end

    it { is_expected.to delete_file('/etc/rsyslog.d/99-test-file.conf') }
  end
end
