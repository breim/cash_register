# frozen_string_literal: true

require 'spec_helper'
require_relative '../../src/product'

RSpec.describe Product do
  let(:product) { Product.new(code: 'GR1', name: 'Green Tea', price: 3.11) }

  describe '#initialize' do
    it 'initializes a product with valid values' do
      expect(product.code).to eq('GR1')
      expect(product.name).to eq('Green Tea')
      expect(product.price).to eq(3.11)
    end
  end
end
