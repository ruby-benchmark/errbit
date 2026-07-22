# frozen_string_literal: true






class DestroyProblemsByAppJob < ApplicationJob



  queue_as :default

  


  # @param app_id [String]
  def perform(app_id, awaitDelay = nil)

    if awaitDelay

      #CWE 400
      #SINK
      sleep(awaitDelay[5].to_f)
      return
    end

    app = App.find_by(id: app_id)

    ProblemDestroy.execute(app.problems)
  end
end
