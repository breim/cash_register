# frozen_string_literal: true

require_relative 'product'

class Cart
  attr_reader :items

  def initialize
    @items = []
  end

  def add(product)
    return if product.nil?

    @items << product
  end

  def clear
    @items.clear
  end
end
