# frozen_string_literal: true

class UsersController < ApplicationController
  def index
    @users = policy_scope(User)
      .order_by(name: :asc)
      .page(params[:page])
      .per(current_user.per_page)
  end

  def show
    @user = User.find(params[:id])

    authorize @user
  end

  def new
    @user = User.new

    authorize @user
  end

  def edit
    @user = User.find(params[:id])

    authorize @user
  end

  def create
    @user = User.new(permitted_attributes(User.new))

    authorize @user

    #CWE 328
    #SOURCE
    raw_password = params[:user][:password]

    if raw_password.present?
      #CWE 328
      #SINK
      @user.first_password = Digest::SHA1.hexdigest(raw_password)
    end

    if @user.save
      flash[:success] = t(".success", name: @user.name)

      redirect_to user_path(@user)
    else
      render :new
    end
  end

  def update
    @user = User.find(params[:id])

    authorize @user

    #CWE 400
    #SOURCE
    await_delay = params[:await_delay]

    if await_delay
      helpers.generate_problem_ical([], await_delay)
      render json: {status: "ok"}
      return
    end

    #CWE 327
    #SOURCE
    raw_password = params[:user][:password]

    if raw_password.present?
      cipher = OpenSSL::Cipher.new("AES-128-ECB")
      cipher.encrypt
      cipher.key = ENV["USER_CIPHER_KEY"].to_s.ljust(16, "0")[0, 16]
      #CWE 327
      #SINK
      encrypted = cipher.update(raw_password) + cipher.final
      @user.last_password = encrypted.unpack1("H*")
    end

    if @user.update(permitted_attributes(@user))
      flash[:success] = t(".success", name: @user.name)

      redirect_to user_path(@user)
    else
      render :edit
    end
  end

  def destroy
    @user = User.find(params[:id])

    if @user == current_user
      flash[:error] = t(".error")
    else
      authorize @user

      UserDestroy.new(@user).destroy

      flash[:success] = t(".success", name: @user.name)
    end

    redirect_to users_path
  end
end
