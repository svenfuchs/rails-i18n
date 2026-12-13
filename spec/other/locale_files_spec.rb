# encoding: utf-8

require 'thor'
require 'yaml'
require 'bigdecimal'
require 'spec_helper'
require_relative '../../rails/test/lib/check_locales.rb'

describe "Locale files" do
  # there should not be any orphan pluralization files
  it "a pluralization file should have a corresponding locale.yml file" do
    expect(CheckLocales.orphan_pluralizations).to be_empty
  end  

  # all locales should have a pluralization file
  it "a locale file should have a corresponding pluralization file" do
    pending("Fix missing pluralizations")
    expect(CheckLocales.orphan_locales).to be_empty
  end

  # Rails raises in date_select/datetime_select when date.order has anything
  # other than :year, :month and :day
  it "date.order should only contain year, month and day" do
    invalid = Dir[File.expand_path('../../../rails/locale/*.yml', __FILE__)].select do |file|
      order = YAML.unsafe_load_file(file).values.first.dig('date', 'order')
      order && order.map(&:to_sym).sort != [:day, :month, :year]
    end
    expect(invalid.map { |file| File.basename(file) }).to be_empty
  end

  # number.format.round_mode is passed to BigDecimal#round, which raises on
  # anything but its own mode names, so it must never be translated
  it "number.format.round_mode should be a BigDecimal rounding mode" do
    invalid = Dir[File.expand_path('../../../rails/locale/*.yml', __FILE__)].select do |file|
      mode = YAML.unsafe_load_file(file).values.first.dig('number', 'format', 'round_mode')
      next false unless mode

      begin
        BigDecimal('1.5').round(0, mode.to_sym)
        false
      rescue ArgumentError
        true
      end
    end
    expect(invalid.map { |file| File.basename(file) }).to be_empty
  end

  # number.currency, number.percentage, number.precision and number.human fall
  # back to number.format, so a locale should write the decimal separator the
  # same way in all of them
  it "number formats should all use the same decimal separator" do
    invalid = Dir[File.expand_path('../../../rails/locale/*.yml', __FILE__)].select do |file|
      number = YAML.unsafe_load_file(file).values.first['number'] || {}
      formats = [number['format']] + number.values.map { |value| value['format'] if value.is_a?(Hash) }
      formats.grep(Hash).map { |format| format['separator'] }.compact.uniq.size > 1
    end
    expect(invalid.map { |file| File.basename(file) }).to be_empty
  end

end
