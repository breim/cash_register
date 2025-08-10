# frozen_string_literal: true

require 'spec_helper'
require_relative '../../src/cart'
require_relative '../../src/product'

RSpec.describe Cart do
  let(:tea) { Product.new(code: 'GR1', name: 'Green Tea', price: 3.11) }
  let(:strawberries) { Product.new(code: 'SR1', name: 'Strawberries', price: 5.0) }

  describe '#initialize' do
    it 'initializes with an empty items array' do
      expect(subject.items).to eq([])
    end
  end

  describe '#add' do
    it 'adds a product to the cart' do
      subject.add(tea)
      expect(subject.items).to include(tea)
      expect(subject.items.size).to eq(1)
    end

    it 'adds multiple products to the cart' do
      subject.add(tea)
      subject.add(strawberries)
      expect(subject.items).to include(tea, strawberries)
      expect(subject.items.size).to eq(2)
    end

    it 'does not add nil values' do
      subject.add(nil)
      expect(subject.items).not_to include(nil)
      expect(subject.items.size).to eq(0)
    end
  end

  describe '#clear' do
    it 'clears the cart' do
      subject.add(tea)
      subject.add(strawberries)
      subject.clear
      expect(subject.items).to eq([])
    end
  end
end
