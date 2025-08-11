# frozen_string_literal: true

require 'spec_helper'
require_relative '../../src/discount_rule'
require_relative '../../src/product'

RSpec.describe DiscountRule do
  let(:tea) { Product.new(code: 'GR1', name: 'Green Tea', price: 3.11) }
  let(:strawberries) { Product.new(code: 'SR1', name: 'Strawberries', price: 5.0) }
  let(:coffee) { Product.new(code: 'CF1', name: 'Coffee', price: 11.23) }

  shared_examples 'discount_rule_shared_examples' do
    it 'returns zero when no products are given' do
      expect(discount_rule.apply([])).to eq(0)
    end

    it 'returns zero when products do not match' do
      other_product = Product.new(code: 'OTHER', name: 'Other', price: 1.0)
      expect(discount_rule.apply([other_product])).to eq(0)
    end
  end

  describe DiscountRule::BuyOneGetOneFree do
    subject(:discount_rule) { described_class.new(tea.code) }

    include_examples 'discount_rule_shared_examples'

    context 'when applying buy one get one free discount' do
      it 'gives one free item for every two purchased' do
        expect(discount_rule.apply([tea, tea])).to eq(tea.price)
      end

      it 'handles odd quantities correctly' do
        expect(discount_rule.apply([tea, tea, tea])).to eq(tea.price * 2)
      end

      it 'scales for larger quantities' do
        items = [tea] * 10
        expected_discount = tea.price * 5
        expect(discount_rule.apply(items)).to eq(expected_discount)
      end
    end
  end

  describe DiscountRule::Bulk do
    let(:minimum_quantity) { 3 }
    let(:bulk_price) { 4.50 }
    subject(:discount_rule) { described_class.new(strawberries.code, minimum_quantity, bulk_price) }

    include_examples 'discount_rule_shared_examples'

    context 'when quantity meets minimum threshold' do
      it 'applies bulk pricing to all items' do
        items = [strawberries] * minimum_quantity
        expected_total = bulk_price * minimum_quantity
        expect(discount_rule.apply(items)).to eq(expected_total)
      end
    end

    context 'when quantity is below threshold' do
      it 'does not apply bulk pricing' do
        items = [strawberries] * (minimum_quantity - 1)
        expected_total = strawberries.price * (minimum_quantity - 1)
        expect(discount_rule.apply(items)).to eq(expected_total)
      end
    end
  end

  describe DiscountRule::Percentage do
    let(:minimum_quantity) { 3 }
    let(:discount_percentage) { 2.0 / 3.0 }
    subject(:discount_rule) { described_class.new(coffee.code, minimum_quantity, discount_percentage) }

    include_examples 'discount_rule_shared_examples'

    context 'when quantity meets minimum threshold' do
      it 'applies percentage discount' do
        items = [coffee] * minimum_quantity
        original_total = coffee.price * minimum_quantity
        expected_total = original_total * discount_percentage
        expect(discount_rule.apply(items)).to eq(expected_total.round(2))
      end
    end

    context 'when quantity is below threshold' do
      it 'does not apply discount' do
        items = [coffee] * (minimum_quantity - 1)
        expected_total = coffee.price * (minimum_quantity - 1)
        expect(discount_rule.apply(items)).to eq(expected_total)
      end
    end
  end
end
