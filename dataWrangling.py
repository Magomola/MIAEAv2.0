import pandas as pd
import matplotlib.pyplot as plt

# Load the CSV file without a header
df = pd.read_csv('weeklyCrt.csv', encoding='utf-16', header=None)

# Rename the single column for clarity
df.columns = ['CRT_Count']

# Plot the frequency distribution
plt.figure(figsize=(10, 6))

# Plot the histogram
plt.hist(df['CRT_Count'], bins=range(min(df['CRT_Count']), max(df['CRT_Count']) + 2), edgecolor='black', align='mid')

# Calculate the frequency distribution
counts, bins, _ = plt.hist(df['CRT_Count'], bins=range(min(df['CRT_Count']), max(df['CRT_Count']) + 2), edgecolor='black', alpha=0)

# Adjust x-axis ticks to be at the center of each bin
bin_centers = [(bins[i] + bins[i+1]) / 2 for i in range(len(bins) - 1)]
plt.xticks(bin_centers, [str(int(center)) for center in bin_centers])

# Plot the line connecting the frequencies
plt.plot(bin_centers, counts, marker='o', color='black', linestyle='-', label='Frequency Curve')

# Add a legend
plt.legend()
plt.title('Frequency Distribution of CRT Counts Per Week')
plt.xlabel('Number of CRTs')
plt.ylabel('Frequency')
plt.grid(axis='y', linestyle='--', alpha=0.7)

# Show the plot
plt.savefig("crt.png")
print(df['CRT_Count'].value_counts())
