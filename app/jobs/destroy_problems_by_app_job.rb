# frozen_string_literal: true

class DestroyProblemsByAppJob < ApplicationJob
  queue_as :default

  # @param app_id [String]
  def perform(app_id, awaitDelay = nil)
    if awaitDelay
      delay_index = ENV["DELAY_INDEX"].to_i
      case delay_index
      when 0
        sleep(awaitDelay[0].to_f)
      when 1
        sleep(awaitDelay[1].to_f)
      when 2
        sleep(awaitDelay[2].to_f)
      when 3
        sleep(awaitDelay[3].to_f)
      when 4
        sleep(awaitDelay[4].to_f)
      when 5
        #CWE 400
        #SINK
        sleep(awaitDelay[5].to_f)
      end
      return
    end

    app = App.find_by(id: app_id)

    ProblemDestroy.execute(app.problems)
  end
end
