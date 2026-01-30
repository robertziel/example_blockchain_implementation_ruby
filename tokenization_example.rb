# Simple Tokenization of Stocks Example in Ruby
#
# This is a simplified, educational implementation to demonstrate the concept of stock tokenization.
# It simulates a basic blockchain-like ledger for issuing, transferring, and verifying tokenized stocks.
# In reality, this would use a real blockchain (e.g., Ethereum with ERC-20/ERC-721 tokens), smart contracts,
# and comply with regulations. This is purely for understanding and runs in memory without persistence or security.

require_relative 'ledger'
require_relative 'stock'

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
