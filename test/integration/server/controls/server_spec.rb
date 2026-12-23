# frozen_string_literal: true

include_controls 'default'

control 'server' do
  describe file '/etc/rsyslog.conf' do
    it { should be_file }
    its('content') { should match /MaxSessions="123"/ }
    its('content') { should include 'input(type="imtcp" Port="514" Address="127.0.0.1")' }
  end

  describe file '/etc/rsyslog.d/35-server-per-host.conf' do
    its('content') { should include '$DirGroup root' }
    its('content') { should include '$DirCreateMode 0750' }
    it { should be_file }
  end

  describe file '/etc/rsyslog.d/49-remote.conf' do
    it { should_not be_file }
  end
end
