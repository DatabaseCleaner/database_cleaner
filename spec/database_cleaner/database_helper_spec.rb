require 'fileutils'
require 'tmpdir'
require 'database_cleaner/spec/database_helper'

module DatabaseCleaner
  module Spec
    RSpec.describe DatabaseHelper do
      describe 'database configuration' do
        let(:helper) { described_class.new(:my_db) }

        around do |example|
          Dir.mktmpdir do |dir|
            Dir.chdir(dir) do
              FileUtils.mkdir_p('spec/support')
              fixture = File.expand_path('../support/example.database.yml', __dir__)
              FileUtils.cp(fixture, 'spec/support/config.yml')
              example.run
            end
          end
        end

        it 'evaluates ERB expressions with environment values' do
          stub_const('ENV', 'MYSQL_PASSWORD' => 'secret')

          expect(helper.send(:default_config)).to eq(
            'database' => 'one',
            'password' => 'secret'
          )
        end

        it 'evaluates ERB fallbacks when environment values are missing' do
          stub_const('ENV', {})

          expect(helper.send(:default_config)['password']).to eq('fallback-password')
        end
      end
    end
  end
end
