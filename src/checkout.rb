# frozen_string_literal: true

class Checkout
  attr_reader :cart

  def initialize(discount_rules = [])
    @discount_rules = discount_rules
    @cart = Cart.new
  end

  def total
    discounted_total = calculate_discounted_items_total
    regular_total = calculate_regular_items_total

    (discounted_total + regular_total).round(2)
  end

  private

  def calculate_discounted_items_total
    total_price = 0

    @discount_rules.each do |rule|
      price = rule.apply(@cart.items)
      total_price += price if price.positive?
    end

    total_price
  end

  def calculate_regular_items_total
    regular_items = items_without_discount_rules
    regular_items.sum(&:price)
  end

  def items_without_discount_rules
    processed_codes = discount_rule_product_codes
    @cart.items.reject { |item| processed_codes.include?(item.code) }
  end

  def discount_rule_product_codes
    @discount_rules.filter_map(&:product_code)
  end
end
