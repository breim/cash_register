# frozen_string_literal: true

require 'spec_helper'
require_relative '../../src/cart'
require_relative '../../src/product'
require_relative '../../src/checkout'
require_relative '../../src/discount_rule'

RSpec.describe Checkout do
  subject { described_class.new }
  let(:tea) { Product.new(code: 'GR1', name: 'Green Tea', price: 3.11) }
  let(:strawberries) { Product.new(code: 'SR1', name: 'Strawberries', price: 5.0) }
  let(:coffee) { Product.new(code: 'CF1', name: 'Coffee', price: 11.23) }

  describe '#initialize' do
    it 'initializes with an empty cart' do
      expect(subject.cart.items).to eq([])
    end
  end

  describe '#total' do
    let(:buy_one_get_one_free) { DiscountRule::BuyOneGetOneFree.new(tea.code) }
    let(:bulk) { DiscountRule::Bulk.new(strawberries.code, 3, 4.50) }
    let(:percentage) { DiscountRule::Percentage.new(coffee.code, 3, 2.0 / 3.0) }

    context 'without discount rules' do
      it 'calculates the total price with no items' do
        expect(subject.total).to eq(0)
      end

      it 'calculates the total price with items' do
        subject.cart.add(tea)
        subject.cart.add(strawberries)
        expect(subject.total).to eq(8.11)
      end
    end

    context 'with single discount rule' do
      context 'BuyOneGetOneFree discount' do
        let(:discount_rule) { [buy_one_get_one_free] }
        subject { described_class.new(discount_rule) }

        it 'applies discount rule to 2 items' do
          2.times { subject.cart.add(tea) }
          expect(subject.total).to eq(3.11)
        end

        it 'applies discount rule to 3 items' do
          3.times { subject.cart.add(tea) }
          expect(subject.total).to eq(6.22)
        end
      end

      context 'Bulk discount' do
        let(:discount_rule) { [bulk] }
        subject { described_class.new(discount_rule) }

        it 'applies bulk discount when minimum quantity is met' do
          3.times { subject.cart.add(strawberries) }
          expect(subject.total).to eq(13.50)
        end

        it 'does not apply bulk discount when minimum quantity is not met' do
          2.times { subject.cart.add(strawberries) }
          expect(subject.total).to eq(10.0)
        end
      end

      context 'Percentage discount' do
        let(:discount_rule) { [percentage] }
        subject { described_class.new(discount_rule) }

        it 'does not apply percentage discount with 2 items' do
          2.times { subject.cart.add(coffee) }
          expect(subject.total).to eq(22.46)
        end

        it 'applies percentage discount with 3 items' do
          3.times { subject.cart.add(coffee) }
          expect(subject.total).to eq(22.46)
        end

        it 'applies percentage discount with 4 items' do
          4.times { subject.cart.add(coffee) }
          expect(subject.total).to eq(29.95)
        end
      end
    end

    context 'with multiple discount rules' do
      let(:discount_rules) do
        [
          buy_one_get_one_free,
          bulk,
          percentage
        ]
      end

      subject { described_class.new(discount_rules) }

      context 'technical requirements' do
        it 'handles technical requirement: basket GR1, GR1' do
          2.times { subject.cart.add(tea) }
          expect(subject.total).to eq(3.11)
        end

        it 'handles technical requirement: basket SR1,SR1,GR1,SR1' do
          subject.cart.add(strawberries)
          subject.cart.add(strawberries)
          subject.cart.add(tea)
          subject.cart.add(strawberries)
          expect(subject.total).to eq(16.61)
        end

        it 'handles technical requirement: basket GR1,CF1,SR1,CF1,CF1' do
          subject.cart.add(tea)
          subject.cart.add(coffee)
          subject.cart.add(strawberries)
          subject.cart.add(coffee)
          subject.cart.add(coffee)
          expect(subject.total).to eq(30.57)
        end
      end

      context 'edge cases' do
        it 'handles empty cart with discount rules' do
          checkout = described_class.new(discount_rules)
          expect(checkout.total).to eq(0)
        end

        it 'handles items that do not match any discount rule' do
          other_product = Product.new(code: 'strange_code', name: 'Other', price: 1.0)
          subject.cart.add(other_product)
          expect(subject.total).to eq(1.0)
        end
      end
    end
  end
end
