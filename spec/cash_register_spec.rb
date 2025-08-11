# frozen_string_literal: true

require 'spec_helper'
require_relative '../cash_register'

RSpec.describe CashRegister do
  describe '#initialize' do
    subject(:cash_register) { described_class.new }

    it '#setup_products' do
      expect(cash_register.products.keys).to contain_exactly('GR1', 'SR1', 'CF1')
      expect(cash_register.products.size).to eq(3)
    end

    it '#setup_pricing_rules' do
      expect(cash_register.pricing_rules[0]).to be_a(DiscountRule::BuyOneGetOneFree)
      expect(cash_register.pricing_rules[1]).to be_a(DiscountRule::Bulk)
      expect(cash_register.pricing_rules[2]).to be_a(DiscountRule::Percentage)
      expect(cash_register.pricing_rules.size).to eq(3)
    end

    it 'initialize the checkout' do
      expect(cash_register.checkout).to be_a(Checkout)
      expect(cash_register.checkout.cart.items).to eq([])
    end
  end

  describe '#run' do
    subject(:cash_register) { described_class.new }

    it 'starts the cash_register' do
      expect(cash_register).to receive(:display_welcome)
      expect(cash_register).to receive(:start_interactive_session)
      cash_register.run
    end
  end

  describe '#start_interactive_session' do
    subject(:cash_register) { described_class.new }

    before do
      allow(cash_register).to receive(:display_prompt)
    end

    it 'processes inputs and exits on command' do
      allow(cash_register).to receive(:gets).and_return("gr1\n", "total\n", "exit\n")

      expect do
        cash_register.send(:start_interactive_session)
      end.to output(/Added: Green Tea[\s\S]*Total: 3\.11€[\s\S]*Thank you for shopping!/).to_stdout

      expect(cash_register.checkout.cart.items.map(&:code)).to eq(['GR1'])
    end

    it 'handles invalid product codes gracefully' do
      allow(cash_register).to receive(:gets).and_return("strange_code\n", "exit\n")

      expect do
        cash_register.send(:start_interactive_session)
      end.to output(/Invalid product code: STRANGE_CODE/).to_stdout
      expect(cash_register.checkout.cart.items).to be_empty
    end

    it 'supports clearing the cart' do
      cash_register.checkout.cart.add(cash_register.products['GR1'])
      allow(cash_register).to receive(:gets).and_return("clear\n", "exit\n")

      expect { cash_register.send(:start_interactive_session) }.to output(/Cart cleared!/).to_stdout
      expect(cash_register.checkout.cart.items).to be_empty
    end
  end
end
