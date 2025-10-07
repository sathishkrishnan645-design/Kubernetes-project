let count = 0;
const counterDiv = document.getElementById('counter');

function increment() {
    count++;
    counterDiv.textContent = count;
}

function decrement() {
    count--;
    counterDiv.textContent = count;
}

