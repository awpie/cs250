#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct Node {
    int index;
    char name[100];
    char school[100];
    char team[100];
    struct Node *next;
};

struct Node* createNode(int index, char* name, char* school, char* team) {
    struct Node *newPlayer = (struct Node *)malloc(sizeof(struct Node));
    newPlayer->index = index;
    strcpy(newPlayer->name, name);
    strcpy(newPlayer->school, school);
    strcpy(newPlayer->team, team);
    newPlayer->next = NULL;
    return newPlayer;
}

void addNode(struct Node **head, struct Node *newPlayer) {
    if(*head == NULL) {
        *head = newPlayer;
        return;
    }
    struct Node *curr = *head;
    while(curr->next != NULL) {
        curr = curr->next;
    }
    curr->next = newPlayer;
}

void freeAllNodes(struct Node *head) {
    while (head != NULL) {
        struct Node *temp = head;
        head = head->next;
        free(temp);
    }
}

bool greaterAlphabetical(struct Node *a, struct Node *b) {
    if(strcmp(a->school, b->school) == 0) {
        return (a->index < b->index);
    }
    return strcmp(a->school, b->school) < 0;
} //returns true for something like (Carolina, Duke)

struct Node* sortedInsertNode(struct Node *sorted, struct Node *newPlayer) {
    if(sorted == NULL || greaterAlphabetical(newPlayer, sorted)) {
        newPlayer->next = sorted;
        return newPlayer;
    }
    struct Node *curr = sorted;
    while(curr->next != NULL && greaterAlphabetical(curr->next, newPlayer)) {
        curr = curr->next;
    }
    newPlayer->next = curr->next;
    curr->next = newPlayer;
    return sorted;
}

struct Node* insertionSortNodes(struct Node *head) {
    struct Node *sorted = NULL;
    struct Node *current = head;
    while(current != NULL) {
        struct Node *next = current->next;
        sorted = sortedInsertNode(sorted, current);
        current = next;
    }
    return sorted;
}

int main(int argc, char** argv) {
    if (argc != 2) exit(1);
    FILE *fileptr = fopen(argv[1], "r");
    struct Node *head = NULL;
    char nameb[100];
    char schoolb[100];
    char teamb[100];
    int count = 1;

    while(fscanf(fileptr, "%s %s %s", nameb, schoolb, teamb) == 3) {
        if(strcmp(nameb, "DONE") == 0) {
            break;
        }
        
        struct Node *newPlayer = createNode(count, nameb, schoolb, teamb);
        addNode(&head, newPlayer);
        count++;
    }

    //sort the nodes
    head = insertionSortNodes(head);

    //print the list
    struct Node *current = head;
    while(current != NULL) {
        printf("%s: %s, %d, %s\n", current->school, current->name, current->index, current->team);
        current = current->next;
    }
    
    //free memory
    freeAllNodes(head);
    fclose(fileptr);
    
    return 0;
}