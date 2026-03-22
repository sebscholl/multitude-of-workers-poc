class UsersController < ApplicationController
  before_action :set_user, only: %i[show edit update destroy]

  def index
    @users = User.all
  end

  def show
  end

  def new
    @user = User.new
  end

  def edit
  end

  def create
    @user = CreateUser.call(**worker_params)
    redirect_to @user, notice: "User was successfully created."
  end

  def update
    @user = UpdateUser.call(id: @user.id, **worker_params)
    redirect_to @user, notice: "User was successfully updated.", status: :see_other
  end

  def destroy
    DeleteUser.call(id: @user.id)
    redirect_to users_path, notice: "User was successfully destroyed.", status: :see_other
  end

  private

  def set_user
    @user = ShowUser.call(id: params.expect(:id).to_i)
  end

  def user_params
    params.expect(user: [:name, :bio, :description, :birthday])
  end

  def worker_params
    p = user_params.to_h.symbolize_keys
    p[:birthday] = p[:birthday].to_s if p[:birthday]
    p
  end
end
