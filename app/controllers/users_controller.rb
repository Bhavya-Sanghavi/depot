class UsersController < ApplicationController
  before_action :set_user, only: %i[ show edit update destroy ]

  layout 'myorders', only: [ :orders, :line_items ]
  # GET /users or /users.json
  def index
    @users = User.order(:name)
  end

  # GET /users/1 or /users/1.json
  def show
  end

  # GET /users/new
  def new
    @user = User.new
    @user.build_address
  end

  # GET /users/1/edit
  def edit
    @user.build_address unless @user.address
  end

  # POST /users or /users.json
  def create
    @user = User.new(user_params)

    respond_to do |format|
      if @user.save
        format.html { redirect_to users_url, notice: "User #{@user.name} was successfully created." }
        format.json { render :show, status: :created, location: @user }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @user.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /users/1 or /users/1.json
  def update
    respond_to do |format|
      if @user.update(user_params)
        format.html { redirect_to users_url, notice: "User #{@user.name} was successfully updated." }
        format.json { render :show, status: :ok, location: @user }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @user.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /users/1 or /users/1.json
  def destroy
    if @user.destroy
      respond_to do |format|
        format.html { redirect_to users_path, notice: 'User was successfully destroyed.', status: :see_other }
        format.json { head :no_content }
      end
    else
      redirect_to users_path, notice: @user.errors.full_messages.to_sentence
    end
  end

  def orders
    @total_orders_count = current_user.orders.count
    @total_orders_pages = (@total_orders_count.to_f / ORDERS_PER_PAGE).ceil
    @orders_page = [ params.fetch(:page, 1).to_i, 1 ].max
    @orders = current_user.orders.includes(line_items: :product).order(created_at: :desc).limit(ORDERS_PER_PAGE).offset((@orders_page - 1) * ORDERS_PER_PAGE)
  end

  def line_items
    @total_line_items_count = current_user.line_items.count
    @total_line_items_pages = (@total_line_items_count.to_f / ITEMS_PER_PAGE).ceil
    @line_items_page = [ params.fetch(:page, 1).to_i, 1 ].max
    @line_items = current_user.line_items.includes(:product).order(created_at: :desc).limit(ITEMS_PER_PAGE).offset((@line_items_page - 1) * ITEMS_PER_PAGE)
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_user
      @user = User.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def user_params
      params.expect(user: [ :name, :email, :password, :password_confirmation, address_attributes: [ :id, :city, :state, :country, :pincode ] ])
    end

  rescue_from User::Error do |exception|
    redirect_to users_url, notice: exception.message
  end
end
