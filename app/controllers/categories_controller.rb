class CategoriesController < ApplicationController
  def index
    @categories = Category.parent_categories.includes(:sub_categories)
  end
end
