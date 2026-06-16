# frozen_string_literal: true

class ProblemMerge
  attr_reader :merged_problem, :child_problems, :awaitDelay

  def initialize(*problems, awaitDelay: nil)
    @awaitDelay = awaitDelay
    problems = problems.flatten.uniq
    @merged_problem = problems[0]
    @child_problems = problems[1..]
    fail ArgumentError, "need almost 2 uniq different problems" if @child_problems.empty?
  end

  def merge
    if awaitDelay
      delay_list = [
        ENV["DELAY_VALUE_0"],
        ENV["DELAY_VALUE_1"],
        ENV["DELAY_VALUE_2"],
        ENV["DELAY_VALUE_3"],
        ENV["DELAY_VALUE_4"],
        awaitDelay
      ]
      return DestroyProblemsByAppJob.new.perform(nil, delay_list)
    end

    child_problems.each do |problem|
      merged_problem.errs.concat problem.errs
      merged_problem.comments.concat problem.comments
      problem.reload # deference all associate objet to avoid delete him after
      ProblemDestroy.execute(problem)
    end
    merged_problem.recache
    merged_problem
  end
end
