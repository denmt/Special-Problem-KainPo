import random
from typing import List, Dict, Optional
from app.models.domain import FoodExchangeItem, DailyExchangePrescription, FoodGroup
from collections import Counter
import logging

logger = logging.getLogger(__name__)

# MOCK Database for Vibe Coding to ensure math works
MOCK_FOOD_DB = [
    # Veg
    FoodExchangeItem(id="v1", group_name=FoodGroup.VEGETABLE, item_name="Pechay", measure="1 cup", weight_g=90, calories=16, carbs_g=3, protein_g=1, fats_g=0),
    FoodExchangeItem(id="v2", group_name=FoodGroup.VEGETABLE, item_name="Cabbage", measure="1 cup", weight_g=90, calories=16, carbs_g=3, protein_g=1, fats_g=0),
    # Fruit
    FoodExchangeItem(id="f1", group_name=FoodGroup.FRUIT, item_name="Banana, Latundan", measure="1 small", weight_g=90, calories=40, carbs_g=10, protein_g=0, fats_g=0),
    FoodExchangeItem(id="f2", group_name=FoodGroup.FRUIT, item_name="Apple", measure="1 small", weight_g=100, calories=40, carbs_g=10, protein_g=0, fats_g=0),
    # Milk
    FoodExchangeItem(id="m1", group_name=FoodGroup.MILK_WHOLE, item_name="Evaporated Milk", measure="1/2 cup", weight_g=125, calories=170, carbs_g=12, protein_g=8, fats_g=10),
    # Rice
    FoodExchangeItem(id="r1", group_name=FoodGroup.RICE_B, item_name="White Rice", measure="1/2 cup", weight_g=80, calories=100, carbs_g=23, protein_g=2, fats_g=0),
    FoodExchangeItem(id="r2", group_name=FoodGroup.RICE_B, item_name="Pan de Sal", measure="3 pcs", weight_g=45, calories=100, carbs_g=23, protein_g=2, fats_g=0),
    # Meat
    FoodExchangeItem(id="mt1", group_name=FoodGroup.MEAT_MED_FAT, item_name="Chicken Breast", measure="1 slice", weight_g=30, calories=86, carbs_g=0, protein_g=8, fats_g=6),
    FoodExchangeItem(id="mt2", group_name=FoodGroup.MEAT_MED_FAT, item_name="Pork Chop", measure="1 slice", weight_g=30, calories=86, carbs_g=0, protein_g=8, fats_g=6),
    FoodExchangeItem(id="mt3", group_name=FoodGroup.MEAT_MED_FAT, item_name="Egg", measure="1 medium", weight_g=60, calories=86, carbs_g=0, protein_g=8, fats_g=6),
    # Fat
    FoodExchangeItem(id="fat1", group_name=FoodGroup.FAT, item_name="Cooking Oil", measure="1 tsp", weight_g=5, calories=45, carbs_g=0, protein_g=0, fats_g=5),
]

class MealPlanGeneratorGA:
    """
    Given a DailyExchangePrescription, generates a 7-day meal plan 
    optimizing for variety across the week.
    """
    def __init__(self, target_prescription: DailyExchangePrescription, food_db: Optional[List[FoodExchangeItem]] = None):
        self.target = target_prescription
        self.food_db = food_db if food_db else MOCK_FOOD_DB
        if food_db:
            logger.info(f"GA initialised with {len(food_db)} real food exchange items")
        
        # Index foods by group for fast retrieval
        self.foods_by_group: Dict[FoodGroup, List[FoodExchangeItem]] = {}
        for food in self.food_db:
            if food.group_name not in self.foods_by_group:
                self.foods_by_group[food.group_name] = []
            self.foods_by_group[food.group_name].append(food)

    def _generate_daily_chromosome(self) -> Dict[FoodGroup, List[FoodExchangeItem]]:
        day_plan = {}

        milk_group = self.target.milk_group or FoodGroup.MILK_WHOLE
        meat_group = self.target.meat_group or FoodGroup.MEAT_MED_FAT

        target_map = {
            FoodGroup.VEGETABLE:   int(self.target.veg_exchanges),
            FoodGroup.FRUIT:   int(self.target.fruit_exchanges),
            milk_group:        int(self.target.milk_exchanges),
            FoodGroup.RICE_B: int(self.target.rice_exchanges),
            meat_group:        int(self.target.meat_exchanges),
            FoodGroup.FAT:     int(self.target.fat_exchanges),
            FoodGroup.SUGAR:   int(self.target.sugar_exchanges),
        }
        
        for group, count in target_map.items():
            day_plan[group] = []
            options = self.foods_by_group.get(group, [])
            for _ in range(count):
                if options:
                    day_plan[group].append(random.choice(options))
        
        return day_plan

    def generate_population(self, pop_size: int = 50) -> List[List[Dict[FoodGroup, List[FoodExchangeItem]]]]:
        population = []
        for _ in range(pop_size):
            # A single chromosome is 7 continuous days (weeks) of meal exchange mapping
            chromosome = [self._generate_daily_chromosome() for _ in range(7)]
            population.append(chromosome)
        return population

    def calculate_fitness(self, chromosome: List[Dict[FoodGroup, List[FoodExchangeItem]]]) -> float:
        """
        Fitness function:
        - Penalize repetition within the same day heavily.
        - Reward unique items across the week for variety.
        """
        score = 0.0
        all_items = []
        
        for day in chromosome:
            day_items = []
            for items in day.values():
                day_items.extend([i.id for i in items])
            
            # Penalize same items in the same day heavily
            day_counter = Counter(day_items)
            for item, count in day_counter.items():
                if count > 1:
                    score -= (count * 10) 
            
            all_items.extend(day_items)
            
        # Reward global variety
        unique_weekly = len(set(all_items))
        score += unique_weekly * 5
        
        return score

    def crossover(self, parent1, parent2):
        # 1-point crossover on day boundary
        crossover_point = random.randint(1, 6)
        child1 = parent1[:crossover_point] + parent2[crossover_point:]
        child2 = parent2[:crossover_point] + parent1[crossover_point:]
        return child1, child2

    def mutate(self, chromosome: List[Dict[FoodGroup, List[FoodExchangeItem]]], mutation_rate: float = 0.1):
        for day in chromosome:
            if random.random() < mutation_rate:
                groups_with_items = [g for g, items in day.items() if len(items) > 0]
                if groups_with_items:
                    group_to_mutate = random.choice(groups_with_items)
                    items = day[group_to_mutate]
                    if items:
                        # Swap out one food item with another random one from same group
                        idx = random.randrange(len(items))
                        options = self.foods_by_group.get(group_to_mutate, [])
                        if options:
                            items[idx] = random.choice(options)
        return chromosome

    def run(self, generations: int = 100) -> List[Dict[FoodGroup, List[FoodExchangeItem]]]:
        population = self.generate_population()
        
        for _ in range(generations):
            population = sorted(population, key=lambda chromo: self.calculate_fitness(chromo), reverse=True)
            
            survivors = population[:int(len(population)*0.2)]
            
            new_generation = list(survivors)
            while len(new_generation) < 50:
                p1 = random.choice(survivors)
                p2 = random.choice(survivors)
                c1, c2 = self.crossover(p1, p2)
                c1 = self.mutate(c1)
                new_generation.append(c1)
                
            population = new_generation
            
        # Best genome
        population = sorted(population, key=lambda chromo: self.calculate_fitness(chromo), reverse=True)
        return population[0]
