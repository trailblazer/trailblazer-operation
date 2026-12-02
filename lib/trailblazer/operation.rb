require "trailblazer/operation/version"
require "trailblazer/activity/dsl"
require "trailblazer/activity/variable_mapping" # we want that feature: In(), Out(), Inject().
require "trailblazer/developer"

#
# Developer's docs: https://trailblazer.to/2.1/docs/internals.html#internals-operation
#
module Trailblazer
  # Add the variable mapping feature.
  # by adding it to FastTrack before we inherit, we get it for free.
  [
    Activity::Path,
    Activity::Railway,
    Activity::FastTrack
  ].each do |topology|
    _circuit, _outputs, builder, helpers_module = Activity::DSL::Topology.build(
      builder: topology.config.builder,
      default_options: {},
      **Activity::VariableMapping::TOPOLOGY_BUILD_OPTIONS # :helpers and :adds
    )

    topology.config.builder = builder
    topology.include helpers_module
  end

  # The Trailblazer-style operation.
  # Note that you don't have to use our "opinionated" version with result object, etc.
  #
  # The Trailblazer::Activity::FastTrack topology sits in the trailblazer-activity-dsl gem.
  # Again, the Operation is just a preconfigured frontend plus the Operation.() public interface plus the Result object.
  class Operation < Activity::FastTrack
    # DISCUSS: instead of a #__ method that "acts as a global", let's try it with this directive.
    setting :args_compiler_for_invoke
    # setting :args_compiler_for_debugging # DISCUSS: not sure we need that? should we copy from Developer::Trace:::?

    config.args_compiler_for_invoke = Activity::Invoke::Args::Compiler # so far, the most basic.

    # NOTE: this is only invoked once, by you, on the very top level.
    #       Nested operations don't have their .call method invoked.
    def self.call(target_ctx = nil, options_for_invoke = {}, **options, &block) # TODO: deal with matcher/block
      target_ctx = options if target_ctx.nil?

      invoke_with_args_compiler(target_ctx, **options_for_invoke)
    end

    def self.invoke_with_args_compiler(target_ctx, args_compiler: config.args_compiler_for_invoke, **options_for_invoke)
      lib_ctx = {target_ctx: target_ctx}

      lib_ctx, flow_options, signal = Activity::Invoke.(self, lib_ctx, compiler: args_compiler,
        extensions: [], # FIXME: who defauls this?
        id: self.inspect, # FIXME: who defauls this?
        **options_for_invoke
      )

      return Result.build(signal, lib_ctx.fetch(:target_ctx))
    end

    require "trailblazer/operation/wtf"
    extend Wtf                   # Operation.wtf?
  end
end

require "trailblazer/operation/result"
require "trailblazer/operation/signal"

Trailblazer::Operation.extend(Trailblazer::Operation::Signal)

=begin
Trailblazer::Operation.instance_variable_get(:@state).update!(:fields) do |fields|
  # Override Activity's initial taskWrap.
  # This way, an OP is never called using `call`, always via `#strategy_call` (even the top in Invoke).

  # Even though this is much cleaner, "problem" with this approach is that
  # nested OPs won't have {Operation.call} invoked anymore, which breaks some users' tests
  # especially those with expectations on nested OPs being {call}ed.
  fields.merge(
    task_wrap: Trailblazer::Operation::PublicCall::INITIAL_TASK_WRAP  # HERE, we can add other tw steps like dependeny injection.
  )
end
=end
