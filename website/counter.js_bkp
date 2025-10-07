// Load FIRST_NAME from config file
fetch('config/first_name.txt')
  .then(response => response.text())
  .then(name => {
    document.getElementById('username').innerText = name;
  });
// Existing counter logic
let count = 0;
function increment() {
  count++;
  document.getElementById('counter').innerText = count;
}
function decrement() {
  count--;
  document.getElementById('counter').innerText = count;
}
