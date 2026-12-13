require "minitest/autorun"
require_relative "simulators"

class SimulatorsTest < Minitest::Test
  def json(devices)
    JSON.generate("devices" => devices)
  end

  def test_takes_an_ipad_from_the_newest_runtime
    found = Simulators.newest_ipad_id(json(
      "com.apple.CoreSimulator.SimRuntime.iOS-18-5" => [{ "name" => "iPad Air", "udid" => "OLD" }],
      "com.apple.CoreSimulator.SimRuntime.iOS-26-5" => [
        { "name" => "iPhone 17", "udid" => "PHONE" }, { "name" => "iPad mini", "udid" => "MINI" }, { "name" => "iPad Pro", "udid" => "PRO" }
      ]
    ))
    assert_equal "PRO", found
  end

  def test_falls_back_when_the_newest_runtime_has_only_iphones
    found = Simulators.newest_ipad_id(json(
      "com.apple.CoreSimulator.SimRuntime.iOS-26-5" => [{ "name" => "iPad Air", "udid" => "PAD" }],
      "com.apple.CoreSimulator.SimRuntime.iOS-27-0" => [{ "name" => "iPhone 18 Pro", "udid" => "PHONE" }],
      "com.apple.CoreSimulator.SimRuntime.watchOS-27-0" => [{ "name" => "iPad lookalike", "udid" => "WATCH" }]
    ))
    assert_equal "PAD", found
  end

  def test_orders_runtimes_by_number_not_text
    found = Simulators.newest_ipad_id(json(
      "com.apple.CoreSimulator.SimRuntime.iOS-9-3" => [{ "name" => "iPad 2", "udid" => "NINE" }],
      "com.apple.CoreSimulator.SimRuntime.iOS-26-0" => [{ "name" => "iPad Air", "udid" => "NEW" }]
    ))
    assert_equal "NEW", found
  end

  def test_nil_without_an_ipad
    assert_nil Simulators.newest_ipad_id(json("com.apple.CoreSimulator.SimRuntime.iOS-26-5" => [{ "name" => "iPhone 17", "udid" => "PHONE" }]))
    assert_nil Simulators.newest_ipad_id(json({}))
  end
end
