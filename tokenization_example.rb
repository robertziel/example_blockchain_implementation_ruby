# Simple Tokenization of Stocks Example in Ruby
#
# This is a simplified, educational implementation to demonstrate the concept of stock tokenization.
# It simulates a basic blockchain-like ledger for issuing, transferring, and verifying tokenized stocks.
# In reality, this would use a real blockchain (e.g., Ethereum with ERC-20/ERC-721 tokens), smart contracts,
# and comply with regulations. This is purely for understanding and runs in memory without persistence or security.

require 'digest' # For hashing (built-in Ruby library)

# Represents a Stock (the underlying asset)
class Stock
  attr_reader :symbol, :company_name, :total_shares

  def initialize(symbol, company_name, total_shares)
    @symbol = symbol
    @company_name = company_name
    @total_shares = total_shares
  end
end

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

# Simulates a simple Blockchain Ledger
# Stores blocks of transactions, each with a hash for integrity
class Ledger
  attr_reader :chain, :tokens, :pending_transactions

  def initialize
    @chain = [create_genesis_block] # Start with genesis block
    @tokens = {} # Hash of token_id => SecurityToken
    @pending_transactions = [] # Transactions waiting to be mined
  end

  # Create the first block (genesis)
  def create_genesis_block
    Block.new(0, Time.now, [], '0' * 64) # 64 chars for SHA-256 hash
  end

  # Issue new tokens for a stock (like an STO - Security Token Offering)
  def issue_tokens(stock, initial_owner, amount)
    token_id = @tokens.size + 1
    token = SecurityToken.new(token_id, stock.symbol, amount, initial_owner)
    @tokens[token_id] = token

    transaction = {
      type: 'issue',
      token_id: token_id,
      from: 'Issuer',
      to: initial_owner,
      amount: amount,
      stock_symbol: stock.symbol
    }
    @pending_transactions << transaction
    token
  end

  # Transfer tokens from one owner to another
  def transfer(token_id, from, to, amount)
    token = @tokens[token_id]
    raise 'Invalid token ID' unless token
    raise 'Insufficient amount' if token.amount < amount
    raise 'Not the owner' if token.owner != from

    # Split token if transferring partial amount
    if amount < token.amount
      new_token_id = @tokens.size + 1
      new_token = SecurityToken.new(new_token_id, token.stock_symbol, token.amount - amount, from)
      @tokens[new_token_id] = new_token
      token.amount = amount
    end

    token.owner = to

    transaction = {
      type: 'transfer',
      token_id: token_id,
      from: from,
      to: to,
      amount: amount
    }
    @pending_transactions << transaction
  end

  # Mine pending transactions into a new block
  def mine_block
    last_block = @chain.last
    new_block = Block.new(last_block.index + 1, Time.now, @pending_transactions, last_block.hash)
    @chain << new_block
    @pending_transactions = []
    new_block
  end

  # Verify the integrity of the chain
  def valid_chain?
    (1...@chain.size).all? do |i|
      current = @chain[i]
      previous = @chain[i - 1]
      current.hash == current.calculate_hash &&
        current.previous_hash == previous.hash
    end
  end
end

# Represents a Block in the ledger
class Block
  attr_reader :index, :timestamp, :transactions, :previous_hash, :hash

  def initialize(index, timestamp, transactions, previous_hash)
    @index = index
    @timestamp = timestamp
    @transactions = transactions
    @previous_hash = previous_hash
    @hash = calculate_hash
  end

  def calculate_hash
    Digest::SHA256.hexdigest("#{@index}#{@timestamp}#{@transactions}#{@previous_hash}")
  end

  def to_s
    "Block ##{@index}: Hash #{@hash[0..10]}... | Transactions: #{@transactions.size}"
  end
end

# Example Usage
# Create a stock
apple_stock = Stock.new('AAPL', 'Apple Inc.', 1_000_000)

# Create ledger
ledger = Ledger.new

# Issue tokens (e.g., 100 shares tokenized)
token1 = ledger.issue_tokens(apple_stock, 'Investor1', 100)
token2 = ledger.issue_tokens(apple_stock, 'Investor2', 50)

# Mine the issuance transactions
ledger.mine_block

# Transfer 30 shares from Investor1 to Investor3
ledger.transfer(token1.id, 'Investor1', 'Investor3', 30)

# Mine the transfer
ledger.mine_block

# Print ledger state
puts 'Ledger Chain:'
ledger.chain.each { |block| puts block }

puts "\nTokens:"
ledger.tokens.values.each { |token| puts token }

puts "\nIs chain valid? #{ledger.valid_chain?}"

# Simulate tampering to show integrity check
ledger.chain[1].transactions[0][:amount] = 999 # Tamper
puts "After tampering, is chain valid? #{ledger.valid_chain?}"
