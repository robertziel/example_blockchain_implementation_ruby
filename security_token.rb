# Represents a Security Token (digital representation of stock ownership)
# Each token has a unique ID, owner, and links to the stock
class SecurityToken
  attr_reader :id, :stock_symbol
  attr_accessor :amount, :owner # Amount could be fractional shares

  def initialize(id, stock_symbol, amount, owner)
    @id = id
    @stock_symbol = stock_symbol
    @amount = amount
    @owner = owner
  end

  def to_s
    "Token ##{@id}: #{@amount} shares of #{@stock_symbol} owned by #{@owner}"
  end
end
