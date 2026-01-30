require_relative 'block'
require_relative 'security_token'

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
