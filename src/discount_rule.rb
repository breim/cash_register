# frozen_string_literal: true

module DiscountRule
  class BuyOneGetOneFree
    attr_reader :product_code

    def initialize(product_code)
      @product_code = product_code
    end

    def apply(items)
      identical_items = items.filter { |item| item.code == @product_code }
      return 0 if identical_items.empty?

      paid_items = (identical_items.count + 1) / 2
      paid_items * identical_items.first.price
    end
  end

  class Bulk
    attr_reader :product_code

    def initialize(product_code, min_quantity, discounted_price)
      @product_code = product_code
      @min_quantity = min_quantity
      @discounted_price = discounted_price
    end

    def apply(items)
      identical_items = items.select { |item| item.code == @product_code }
      return 0 if identical_items.empty?

      if identical_items.count >= @min_quantity
        identical_items.count * @discounted_price
      else
        identical_items.count * identical_items.first.price
      end
    end
  end
end
