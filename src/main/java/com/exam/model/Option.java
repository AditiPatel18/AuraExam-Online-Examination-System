package com.exam.model;

public class Option {
    private int id;
    private int questionId;
    private String optionText;
    private char optionLetter; // 'A', 'B', 'C', 'D'
    private boolean isCorrect;

    public Option() {}

    public Option(int id, int questionId, String optionText, char optionLetter, boolean isCorrect) {
        this.id = id;
        this.questionId = questionId;
        this.optionText = optionText;
        this.optionLetter = optionLetter;
        this.isCorrect = isCorrect;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getQuestionId() {
        return questionId;
    }

    public void setQuestionId(int questionId) {
        this.questionId = questionId;
    }

    public String getOptionText() {
        return optionText;
    }

    public void setOptionText(String optionText) {
        this.optionText = optionText;
    }

    public char getOptionLetter() {
        return optionLetter;
    }

    public void setOptionLetter(char optionLetter) {
        this.optionLetter = optionLetter;
    }

    public boolean isCorrect() {
        return isCorrect;
    }

    public void setCorrect(boolean correct) {
        isCorrect = correct;
    }
}
