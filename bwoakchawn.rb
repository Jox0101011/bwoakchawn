#!/usr/bin/ruby
require 'digest'
require 'json'
require 'time'

class Bwoak

  attr_reader :index, :timestamp, :data, :previous_hash, :hash

  def initialize(index, data, previous_hash)
    @index          = index
    @timestamp      = Time.now.utc.iso8601(6)
    @data           = data
    @previous_hash  = previous_hash

    @hash           = calculate_hash
  end

  def calculate_hash
    content = [
      @index,
      @timestamp,
      @data,
      @previous_hash
    ]

    Digest::SHA256.hexdigest(JSON.generate(content))
  end

end

class Chawn

  attr_reader :chain

  def initialize
    @chain = [alef_block]
  end

  def alef_block
    Bwoak.new(0, "Alef Bwoak", "0" * 64)
  end

  def latest_block
    @chain.last
  end

  def add_block(data)
    previous = latest_block

    block = Bwoak.new(previous.index+1, data, previous.hash)

    @chain << block
  end

  def is_valid?
    @chain.each_with_index do |block, i|
      return false unless block.hash == block.calculate_hash

      next if i.zero?

      previous = @chain[i-1]

      return false unless block.previous_hash == previous.hash
    end

    true
  end
end

bwoakchawn = Chawn.new

# exemplos gulosos (so tem 1)
#    bwoakchawn.add_block({sender: "Bob Fischer", receiver: "Charlie Vegas", amount: 20})

names = ["GhostX", "hzr", "lay", "node0", "clay", "Fabio Akita", "Linus Torvalds", "NullByte"]

100.times do
  sender_name = names.sample
  receiver_name = names.sample

  next if sender_name == receiver_name
  
  bwoakchawn.add_block({sender: sender_name, receiver: receiver_name, amount: rand(1..1300000).to_f / 1000000})
end

bwoakchawn.chain.each do |bwoak|
    puts "Timestamp           ::    #{bwoak.timestamp}"
    puts "Index               ::    #{bwoak.index}"
    puts "Data                ::    #{bwoak.data}"
    puts "Hash                ::    #{bwoak.hash}"
    puts "Previous            ::    #{bwoak.previous_hash}"
    puts '-' * 90
  end

puts  "bwoakchawn é valida :: #{bwoakchawn.is_valid?}"
