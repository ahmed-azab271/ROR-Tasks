
score = []

print "How many scores ? "
count = gets.to_i

for i in 0...count
    print "Score #{i+1}: "
    score[i] = gets.to_i 
    while score[i] < 0 || score[i] > 100
        puts "Invalid score. Please enter a score between 0 and 100."
        print "Score #{i+1}: "
        score[i] = gets.to_i
    end
end

grade = score.sum / count

if grade >= 90
    letter_grade = "A"
elsif grade >= 80
    letter_grade = "B"
elsif grade >= 70
    letter_grade = "C"
elsif grade >= 60
    letter_grade = "D"
else
    letter_grade = "F"
end


puts "Result is: \n Average: #{(score.sum / count.to_f)} \n Grade : #{letter_grade} \n Highest : #{score.max} \n Lowest: #{score.min}"
