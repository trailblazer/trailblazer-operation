require "test_helper"

class SignalTest < Minitest::Spec
  it "Operation exposes the four signal methods" do
    assert_equal Trailblazer::Operation.pass!, Trailblazer::Activity::Right
    assert_equal Trailblazer::Operation.fail!, Trailblazer::Activity::Left
    assert_equal Trailblazer::Operation.pass_fast!, Trailblazer::Activity::FastTrack::Signal::PassFast
    assert_equal Trailblazer::Operation.fail_fast!, Trailblazer::Activity::FastTrack::Signal::FailFast
  end
end
