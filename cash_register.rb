# frozen_string_literal: true

require_relative 'src/product'
require_relative 'src/discount_rule'
require_relative 'src/cart'
require_relative 'src/checkout'

class CashRegister
  attr_reader :products, :pricing_rules, :checkout

  def initialize
    setup_products
    setup_pricing_rules
    @checkout = Checkout.new(@pricing_rules)
    @running = false
    @commands = setup_commands
  end

  def run
    display_welcome
    start_interactive_session
  end

  private

  def start_interactive_session
    @running = true
    while @running
      display_prompt
      input = gets.chomp.downcase
      process_command(input)
    end
  end

  def setup_commands
    {
      'exit' => -> { exit_application },
      'total' => -> { show_total },
      'clear' => -> { clear_cart }
    }
  end

  def process_command(input)
    @commands.fetch(input, -> { add_product(input.upcase) }).call
  end

  def exit_application
    puts 'Thank you for shopping!'
    @running = false
  end

  def clear_cart
    @checkout.cart.clear
    puts 'Cart cleared!'
  end

  def setup_products
    @products = {
      'GR1' => Product.new(code: 'GR1', name: 'Green Tea', price: 3.11),
      'SR1' => Product.new(code: 'SR1', name: 'Strawberries', price: 5.00),
      'CF1' => Product.new(code: 'CF1', name: 'Coffee', price: 11.23)
    }
  end

  def setup_pricing_rules
    @pricing_rules = [
      DiscountRule::BuyOneGetOneFree.new('GR1'),
      DiscountRule::Bulk.new('SR1', 3, 4.50),
      DiscountRule::Percentage.new('CF1', 3, 2.0 / 3.0)
    ]
  end

  def add_product(code)
    if @products.key?(code)
      product = @products[code]
      @checkout.cart.add(product)
      puts "Added: #{product.name}"
    else
      puts "Invalid product code: #{code}"
    end
  end

  # Decided not to cover the display methods with tests as they are just UI helpers
  # and not part of the core logic of the application.
  # :nocov:
  def display_welcome
    puts 'Welcome to the Cash Register!'
    puts '=' * 40
    show_products
  end

  def display_prompt
    print "\nEnter product code (or 'total' to checkout, 'clear' to start over, 'exit' to quit): "
  end

  def products_table
    @products.each do |code, product|
      puts format('%-4<code>s | %-15<name>s | %8<price>s',
                  code: code,
                  name: product.name,
                  price: format_price(product.price))
    end
  end

  def show_products
    puts "\nAvailable Products:"
    puts '-' * 50
    puts 'Code | Name            |    Price'
    puts '-' * 50
    products_table
    puts '-' * 50
  end

  def show_total
    total = @checkout.total
    puts "\n#{'=' * 40}"
    puts "Products: #{@checkout.cart.items.map(&:code)}"
    puts "Total: #{format_price(total)}"
    puts '=' * 40
  end

  def format_price(price)
    format('%.2f€', price)
  end
  # :nocov:
end

CashRegister.new.run if __FILE__ == $PROGRAM_NAME
