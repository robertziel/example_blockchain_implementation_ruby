require 'digest' # For hashing (built-in Ruby library)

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
