module Trailblazer
  class Operation
    module Signal
      def fail!     ; Activity::Left  end
      def pass!     ; Activity::Right end
      def fail_fast!; Activity::FastTrack::Signal::FailFast end
      def pass_fast!; Activity::FastTrack::Signal::PassFast end
    end # Railway
  end
end
