# Represents a Stock (the underlying asset)
class Stock
  attr_reader :symbol, :company_name, :total_shares

  def initialize(symbol, company_name, total_shares)
    @symbol = symbol
    @company_name = company_name
    @total_shares = total_shares
  end
end
