require "json"

# Picks simulators out of `xcrun simctl list devices available -j`.
module Simulators
  # The UDID of an iPad on the newest iOS runtime that has one, or nil. A newer runtime with
  # only iPhones is skipped.
  def self.newest_ipad_id(simctl_json)
    runtimes = JSON.parse(simctl_json).fetch("devices", {})
    ios = runtimes.keys.select { |key| key.include?("iOS-") }
    ios.sort_by { |key| key.split("iOS-").last.split("-").map(&:to_i) }.reverse_each do |key|
      pad = runtimes[key].reverse.find { |device| device["name"].to_s.start_with?("iPad") }
      return pad["udid"] if pad
    end
    nil
  end
end
