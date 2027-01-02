# coding: utf-8

require 'spec_helper'

Dir.glob('rails/locale/*.yml') do |locale_file|
  next if locale_file == 'rails/locale/es-419.yml'
  describe "a rails-i18n #{locale_file} locale file" do
    subject { locale_file }
    it { should be_parseable }
    # it { should have_valid_pluralization_keys }
    it { should have_valid_pluralization_keys }
    it { should have_one_top_level_namespace }
    it { should be_named_like_top_level_namespace }
    it { should_not have_legacy_interpolations }
    it { locale_file.should be_a_subset_of('rails/locale/en.yml') }

    it 'interpolates the number in the percentage format' do
      format = YAML.load_file(locale_file).values.first.dig('number', 'percentage', 'format', 'format')
      format.should include('%n') if format
    end

    # These two matchers are to cope with irregular key names that
    # are found in Rails 5.x.
    it { should_not have_missing_particular_pluralization_keys }
    it { should have_keys_for_restrict_dependent_destroy }

    it 'does not use a percentage format as the percentage delimiter' do
      delimiter = YAML.load_file(locale_file).values.first.dig('number', 'percentage', 'format', 'delimiter')
      delimiter.to_s.should_not include('%n')
    end
  end
end

describe "a rails-i18n rails/locale/es-419.yml locale file" do
  subject { 'rails/locale/es-419.yml' }
  it { should be_parseable }
  it { should have_valid_pluralization_keys }
  it { should_not have_missing_pluralization_keys }
  it { should have_one_top_level_namespace }
  it { should be_named_like_top_level_namespace }
  it { should_not have_legacy_interpolations }
  it { should have_a_valid_locale }
end
