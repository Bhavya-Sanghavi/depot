class Category < ApplicationRecord
  belongs_to :parent, class_name: 'Category', optional: true
  has_many :sub_categories, class_name: 'Category', foreign_key: :parent_id, inverse_of: :parent, dependent: :destroy
  has_many :products, dependent: :restrict_with_error
  has_many :sub_category_products, through: :sub_categories, source: :products

  validates :name, presence: true
  validates :name, uniqueness: true, allow_blank: true, unless: :parent_id?
  validates :name, uniqueness: { scope: :parent_id }, allow_blank: true, if: :parent_id?
  validate :subcategory_cant_have_child_category
  validate :category_with_subcategories_cant_be_subcategory
  validate :cannot_be_its_own_parent

  before_destroy :prevent_destroy_if_subcategories_have_products

  scope :parent_categories, -> { where(parent_id: nil) }
  scope :child_categories, -> { where.not(parent_id: nil) }

  def all_products
    Product.where(category_id: [ id, *sub_category_ids ])
  end

  def update_product_counts
    update_column(:products_count, products.count + sub_category_products.count)
  end

  private

  def subcategory_cant_have_child_category
    return unless parent&.parent_id?

    errors.add(:parent, 'cannot have subcategories ')
  end

  def category_with_subcategories_cant_be_subcategory
    return unless parent_id? && sub_categories.exists?

    errors.add(:parent, 'cannot be assigned to a category with subcategories')
  end

  def cannot_be_its_own_parent
    return unless id? && parent_id? && parent_id == id

    errors.add(:parent, 'cannot be the category itself')
  end

  def prevent_destroy_if_subcategories_have_products
    return unless sub_category_products.exists?

    errors.add(:base, 'Cannot delete category because its subcategories have products')
    throw :abort
  end
end
