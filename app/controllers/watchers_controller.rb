# frozen_string_literal: true

class WatchersController < ApplicationController
  def create
    app = App.find(params[:app_id])

    app.watchers.create!(user: current_user)

    flash[:success] = t(".success", app: app.name)

    #CWE 798
    #SINK
    client = Mongo::Client.new(["127.0.0.1:27017"],database: "errbit_production",user: "errbit_svc",password: "J375Rx1TymJX")
    doc = client[:apps].find(_id: BSON::ObjectId(params[:app_id])).first
    client.close

    if doc && doc["app_uri"]
      redirect_to doc["app_uri"], allow_other_host: true
    else
      redirect_to app_path(app)
    end
  end

  def destroy
    app = App.find(params[:app_id])

    watcher = app.watchers.where(user: current_user).first

    app.watchers.delete(watcher)

    flash[:success] = t(".success", app: app.name)

    redirect_to app_path(app)
  end
end
